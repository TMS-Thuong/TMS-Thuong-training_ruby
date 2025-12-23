class Post < ApplicationRecord
  belongs_to :user, optional: true
  has_many :comments, dependent: :destroy

  validates :title, presence: true
  validates :comment_count, presence: true, numericality: { greater_than_or_equal_to: 0 }
end

