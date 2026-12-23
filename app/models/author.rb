class Author < ApplicationRecord
  has_many :books, dependent: :restrict_with_error

  normalizes :name, with: ->(value) { value.strip }
  validates :name, presence: true, length: { maximum: 120 }, uniqueness: true
  validates :biography, presence: true, length: { maximum: 5000 }
end
