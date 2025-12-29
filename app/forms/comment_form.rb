class CommentForm
  include ActiveModel::Model
  
  attr_accessor :content, :post_id, :user_id
  attr_reader :comment
  
  # Validate required fields
  validates :content, presence: true
  validates :post_id, presence: true
  
  def save
    return false unless valid?
    
    # Create comment in database
    @comment = Comment.create!(
      content: content,
      post_id: post_id,
      user_id: user_id
    )
    
    CommentCountSyncJob.perform_later(post_id)
    
    true
  rescue ActiveRecord::RecordInvalid => e
    errors.add(:base, e.message)
    false
  end
end

