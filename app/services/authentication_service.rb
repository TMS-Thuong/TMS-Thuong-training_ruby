class AuthenticationService
  def self.login(email:, password:)
    form = Authentication::LoginForm.new(email: email, password: password)
    
    return { success: false, errors: form.errors } unless form.valid?

    user = form.user
    tokens = JwtService.generate_token_pair(user.id)
    
    revoke_all_user_sessions(user)
    
    cleanup_old_tokens(user)
    
    session_token = create_session_token(user, tokens)
    
    if session_token.persisted?
      { 
        success: true, 
        user: user, 
        access_token: tokens[:access_token],
        refresh_token: tokens[:refresh_token]
      }
    else
      { 
        success: false, 
        errors: session_token.errors 
      }
    end
  end

  def self.logout(refresh_token:)
    return { success: false, errors: { refresh_token: ['is required'] } } if refresh_token.blank?

    unless refresh_token.match?(/^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/)
      return { success: false, errors: { refresh_token: ['is invalid format'] } }
    end

    decoded = JwtService.decode_token(refresh_token)
    return { success: false, errors: { refresh_token: ['is invalid or expired'] } } if decoded.nil?

    refresh_token_digest = Digest::SHA256.hexdigest(refresh_token)
    session_token = SessionToken.find_by(refresh_token_digest: refresh_token_digest)
    
    return { success: false, errors: { refresh_token: ['is invalid'] } } if session_token.nil?
    return { success: false, errors: { refresh_token: ['is already revoked'] } } if session_token.revoked?
    
    session_token.update(revoked_at: Time.current)
    { success: true }
  end

  def self.refresh(refresh_token:)
    return { success: false, errors: { refresh_token: ['is required'] } } if refresh_token.blank?

    unless refresh_token.match?(/^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/)
      return { success: false, errors: { refresh_token: ['is invalid format'] } }
    end

    decoded = JwtService.decode_token(refresh_token)
    return { success: false, errors: { refresh_token: ['is invalid or expired'] } } if decoded.nil?

    return { success: false, errors: { refresh_token: ['is not a refresh token'] } } if decoded[:type] != 'refresh'

    user = User.find_by(id: decoded[:user_id])
    return { success: false, errors: { refresh_token: ['user not found'] } } if user.nil?

    refresh_token_digest = Digest::SHA256.hexdigest(refresh_token)
    session_token = SessionToken.find_by(refresh_token_digest: refresh_token_digest, user_id: user.id)
    
    return { success: false, errors: { refresh_token: ['is invalid'] } } if session_token.nil?
    return { success: false, errors: { refresh_token: ['is revoked'] } } if session_token.revoked?
    return { success: false, errors: { refresh_token: ['is expired'] } } if session_token.expired?

    new_tokens = JwtService.generate_token_pair(user.id)
    
    session_token.update(revoked_at: Time.current)
    
    cleanup_old_tokens(user)
    
    new_session_token = create_session_token(user, new_tokens)
    
    if new_session_token.persisted?
      { 
        success: true, 
        user: user, 
        access_token: new_tokens[:access_token],
        refresh_token: new_tokens[:refresh_token]
      }
    else
      { 
        success: false, 
        errors: new_session_token.errors 
      }
    end
  end

  private

  def self.create_session_token(user, tokens)
    access_token_digest = Digest::SHA256.hexdigest(tokens[:access_token])
    refresh_token_digest = Digest::SHA256.hexdigest(tokens[:refresh_token])
    expires_at = Time.current + JwtService::REFRESH_TOKEN_EXPIRY

    SessionToken.create(
      user: user,
      access_token_digest: access_token_digest,
      refresh_token_digest: refresh_token_digest,
      expires_at: expires_at
    )
  end

  def self.revoke_all_user_sessions(user)
    SessionToken.where(user: user, revoked_at: nil)
                .where("expires_at > ?", Time.current)
                .update_all(revoked_at: Time.current)
  end

  def self.cleanup_old_tokens(user)
    SessionToken.where(user: user)
               .where.not(revoked_at: nil)
               .delete_all
    
    SessionToken.where(user: user)
               .where("expires_at < ?", Time.current)
               .delete_all
  end
end

