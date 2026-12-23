class Category < ApplicationRecord
  has_many :books, dependent: :restrict_with_error

  normalizes :name, with: ->(value) { value.strip }
  validates :name, presence: true, length: { maximum: 80 }, uniqueness: true
  validates :description, presence: true, length: { maximum: 2000 }
end
