class Loan < ApplicationRecord
  belongs_to :user
  belongs_to :book

  scope :active, -> { where(returned_on: nil) }
  scope :overdue, -> { active.where("due_on < ?", Date.current) }

  validates :borrowed_on, :due_on, presence: true
  validates :book_id, uniqueness: { scope: :user_id, conditions: -> { active },
    message: "уже выдана вам" }, if: -> { returned_on.nil? }
  validate :dates_are_valid
  validate :copy_is_available, on: :create
  validate :identity_is_unchanged, on: :update

  # Row locking serializes check-and-create on PostgreSQL, including simultaneous requests.
  def self.checkout!(book:, user:)
    book.with_lock do
      create!(book: book, user: user, borrowed_on: Date.current, due_on: 14.days.from_now.to_date)
    end
  end

  def return_book!
    book.with_lock do
      reload
      update!(returned_on: Date.current) unless returned_on?
    end
  end

  def overdue?
    returned_on.nil? && due_on < Date.current
  end

  private

  def copy_is_available
    errors.add(:book, "нет свободных экземпляров") if book && book.available_copies <= 0
  end

  def dates_are_valid
    if borrowed_on && borrowed_on > Date.current
      errors.add(:borrowed_on, "не может быть в будущем")
    end
    if due_on && borrowed_on && due_on <= borrowed_on
      errors.add(:due_on, "должен быть позже даты выдачи")
    end
    if returned_on && borrowed_on && (returned_on < borrowed_on || returned_on > Date.current)
      errors.add(:returned_on, "должна быть между датой выдачи и сегодняшним днём")
    end
  end

  def identity_is_unchanged
    if will_save_change_to_book_id? || will_save_change_to_user_id? || will_save_change_to_borrowed_on?
      errors.add(:base, "Нельзя менять книгу, читателя или дату существующей выдачи")
    end
    if returned_on_in_database && will_save_change_to_returned_on?
      errors.add(:returned_on, "уже зафиксирована")
    end
  end
end
