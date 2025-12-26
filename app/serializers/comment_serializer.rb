class CommentSerializer
  include JSONAPI::Serializer
  
  attributes :content, :created_at, :updated_at
end


