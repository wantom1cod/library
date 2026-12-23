class Book < ApplicationRecord
  belongs_to :author
  belongs_to :category
  has_many :loans, dependent: :restrict_with_error

  normalizes :title, with: ->(value) { value.strip }
  normalizes :isbn, with: ->(value) { value.delete(" -") }
  before_validation :normalize_title_for_search
  validates :title, presence: true, length: { maximum: 200 }
  validates :description, presence: true, length: { maximum: 5000 }
  validates :isbn, presence: true, uniqueness: true,
    format: { with: /\A97[89]\d{10}\z/, message: "должен содержать 13 цифр ISBN-13" }
  validates :published_year, numericality: { only_integer: true, greater_than: 0,
    less_than_or_equal_to: ->(_) { Date.current.year } }
  validates :copies_count, numericality: { only_integer: true, in: 1..1000 }
  validate :isbn_checksum
  validate :enough_copies_for_existing_loans, on: :update

  def available_copies
    copies_count - loans.active.count
  end

  private

  def normalize_title_for_search
    self.title_normalized = title.to_s.downcase
  end

  def isbn_checksum
    return unless isbn&.match?(/\A97[89]\d{10}\z/)

    sum = isbn.chars.map(&:to_i).each_with_index.sum { |digit, index| digit * (index.even? ? 1 : 3) }
    errors.add(:isbn, "содержит неверную контрольную цифру") unless (sum % 10).zero?
  end

  def enough_copies_for_existing_loans
    if copies_count.present? && copies_count < loans.active.count
      errors.add(:copies_count, "не может быть меньше количества выданных книг")
    end
  end
end
