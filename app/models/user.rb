class User < ApplicationRecord
  has_secure_password
  enum :role, { user: 0, admin: 1 }, default: :user, validate: true
  has_many :loans, dependent: :restrict_with_error

  normalizes :email, with: ->(value) { value.strip.downcase }
  normalizes :name, with: ->(value) { value.strip }

  validates :name, presence: true, length: { maximum: 80 }
  validates :email, presence: true, length: { maximum: 254 },
    format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: true
  validates :password, length: { minimum: 10, maximum: 72 }, allow_nil: true
  validates :password_confirmation, presence: true, if: -> { password.present? }
end
