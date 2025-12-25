class SessionToken < ApplicationRecord
  belongs_to :user

  validates :refresh_token_digest, presence: true, uniqueness: true
  validates :access_token_digest, presence: true, uniqueness: true
  validates :expires_at, presence: true

  scope :valid, -> { where("expires_at > ?", Time.current).where(revoked_at: nil) }
  scope :expired, -> { where("expires_at <= ?", Time.current) }
  scope :active, -> { where(revoked_at: nil) }

  def revoked?
    revoked_at.present?
  end

  def expired?
    expires_at <= Time.current
  end

  def token_valid?
    !revoked? && !expired?
  end
end

