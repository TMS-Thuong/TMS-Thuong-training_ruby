class CommentsController < ApplicationController
  def create
    form = CommentForm.new(
      content: params[:comment]&.dig(:content),
      post_id: params[:post_id],
      user_id: current_user&.id
    )
    
    if form.save
      render json: CommentSerializer.new(form.comment).serializable_hash, status: :created
    else
      render json: { errors: form.errors.full_messages }, status: :unprocessable_content
    end
  end
end

