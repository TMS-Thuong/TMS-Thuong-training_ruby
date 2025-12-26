class JwtService
  SECRET_KEY = Rails.application.credentials.secret_key_base || ENV['SECRET_KEY_BASE'] || 'development_secret_key'
  ACCESS_TOKEN_EXPIRY = 15.minutes
  REFRESH_TOKEN_EXPIRY = 7.days

  class << self
    def encode_access_token(payload)
      payload[:exp] = Time.current.to_i + ACCESS_TOKEN_EXPIRY.to_i
      JWT.encode(payload, SECRET_KEY, 'HS256')
    end

    def encode_refresh_token(payload)
      payload[:exp] = Time.current.to_i + REFRESH_TOKEN_EXPIRY.to_i
      JWT.encode(payload, SECRET_KEY, 'HS256')
    end

    def decode_token(token)
      decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: 'HS256' })
      decoded[0].with_indifferent_access
    rescue JWT::DecodeError, JWT::ExpiredSignature => e
      nil
    end

    def generate_token_pair(user_id)
      access_payload = { user_id: user_id, type: 'access' }
      refresh_payload = { user_id: user_id, type: 'refresh' }
      
      {
        access_token: encode_access_token(access_payload),
        refresh_token: encode_refresh_token(refresh_payload)
      }
    end
  end
end


