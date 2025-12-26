class PostDetailSerializer
  include JSONAPI::Serializer
  
  attributes :title, :body, :comment_count, :created_at, :updated_at
end


