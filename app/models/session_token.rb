class SessionToken < ApplicationRecord
  belongs_to :user

  validates :refresh_token_digest, presence: true, uniqueness: true
  validates :access_token_digest, presence: true, uniqueness: true
  validates :expires_at, presence: true

  scope :valid, -> { where("expires_at > ?", Time.current) }
  scope :expired, -> { where("expires_at <= ?", Time.current) }
end

