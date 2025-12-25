module Authenticable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!
  end

  private

  def authenticate_user!
    token = extract_token_from_header
    return render_unauthorized('Missing authentication token') if token.blank?

    decoded = JwtService.decode_token(token)
    return render_unauthorized('Invalid or expired token') if decoded.nil?

    return render_unauthorized('Invalid token type') if decoded[:type] != 'access'

    @current_user = User.find_by(id: decoded[:user_id])
    return render_unauthorized('User not found') if @current_user.nil?

    access_token_digest = Digest::SHA256.hexdigest(token)
    session_token = SessionToken.find_by(access_token_digest: access_token_digest)
    return render_unauthorized('Token has been revoked') if session_token&.revoked?
  end

  def current_user
    @current_user
  end

  def extract_token_from_header
    auth_header = request.headers['Authorization']
    return nil if auth_header.blank?

    auth_header.split(' ').last
  end

  def render_unauthorized(message)
    render json: { errors: [message] }, status: :unauthorized
  end
end

