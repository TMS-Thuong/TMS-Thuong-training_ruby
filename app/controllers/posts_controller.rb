class PostsController < ApplicationController
  def index
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    offset = (page - 1) * per_page
    
    posts = Post.order(created_at: :desc).limit(per_page).offset(offset)
    
    render json: {
      data: posts.map { |post| PostSerializer.new(post).serializable_hash[:data] },
      meta: {
        current_page: page,
        per_page: per_page
      }
    }
  end

  def show
    post = Post.find(params[:id])
    
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    offset = (page - 1) * per_page
    
    comments = post.comments.order(created_at: :desc).limit(per_page).offset(offset)
    
    total_count = post.comment_count
    
    render json: {
      data: PostDetailSerializer.new(post).serializable_hash[:data],
      comments: CommentSerializer.new(comments).serializable_hash[:data],
      meta: {
        current_page: page,
        per_page: per_page,
        total_pages: (total_count.to_f / per_page).ceil,
        total_count: total_count
      }
    }
  end
end

