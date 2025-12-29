class PostSerializer
  include JSONAPI::Serializer
  
  attributes :title, :body, :comment_count
end

