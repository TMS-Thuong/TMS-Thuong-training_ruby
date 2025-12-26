class UserSerializer
  include JSONAPI::Serializer

  set_type :user

  attributes :email, :name, :created_at, :updated_at
end

