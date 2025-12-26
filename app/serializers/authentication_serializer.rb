class AuthenticationSerializer
  def self.serialize_login(result)
    if result[:success]
      AuthenticationResponseSerializer.serialize_success(
        user: result[:user],
        access_token: result[:access_token],
        refresh_token: result[:refresh_token]
      )
    else
      AuthenticationResponseSerializer.serialize_error(
        errors: result[:errors],
        status: '401'
      )
    end
  end

  def self.serialize_refresh(result)
    if result[:success]
      AuthenticationResponseSerializer.serialize_success(
        user: result[:user],
        access_token: result[:access_token],
        refresh_token: result[:refresh_token]
      )
    else
      AuthenticationResponseSerializer.serialize_error(
        errors: result[:errors],
        status: '401'
      )
    end
  end

  def self.serialize_logout(result)
    if result[:success]
      AuthenticationResponseSerializer.serialize_message(
        message: 'Logged out successfully'
      )
    else
      AuthenticationResponseSerializer.serialize_error(
        errors: result[:errors],
        status: '422'
      )
    end
  end
end

