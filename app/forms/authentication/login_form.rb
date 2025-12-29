class Authentication::LoginForm
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :email, :string
  attribute :password, :string

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true

  validate :validate_user_credentials

  def user
    @user ||= User.find_by(email: email&.downcase&.strip) if email.present?
  end

  def valid_password?
    user&.authenticate(password)
  end

  private

  def validate_user_credentials
    return if email.blank? || password.blank? 

    if user.nil? || !valid_password?
      errors.add(:base, 'Invalid email or password')
    end
  end
end

