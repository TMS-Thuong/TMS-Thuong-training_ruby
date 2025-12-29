class AuthenticationResponseSerializer
  include JSONAPI::Serializer

  def self.serialize_success(user:, access_token:, refresh_token:)
    user_data = UserSerializer.new(user).serializable_hash
    
    {
      data: user_data[:data],
      meta: {
        access_token: access_token,
        refresh_token: refresh_token
      }
    }
  end

  def self.serialize_error(errors:, status: '422')
    error_objects = normalize_errors(errors).map do |error|
      {
        status: status,
        title: error[:title] || 'Validation Error',
        detail: error[:detail] || error.to_s
      }
    end

    { errors: error_objects }
  end

  def self.serialize_message(message:)
    {
      data: {
        type: 'message',
        id: nil,
        attributes: {
          message: message
        }
      }
    }
  end

  private

  def self.normalize_errors(errors)
    if errors.respond_to?(:full_messages)
      errors.full_messages.map { |msg| { detail: msg } }
    elsif errors.is_a?(Hash)
      errors.flat_map do |key, messages|
        Array(messages).map { |msg| { title: key.to_s, detail: msg } }
      end
    elsif errors.is_a?(Array)
      errors.map { |error| { detail: error.to_s } }
    else
      [{ detail: errors.to_s }]
    end
  end
end

