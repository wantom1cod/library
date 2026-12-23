class LoansController < ApplicationController
  before_action :require_login

  def index
    @loans = current_user.loans.includes(:book).order(created_at: :desc)
  end

  def create
    book = Book.find(params[:book_id])
    Loan.checkout!(book: book, user: current_user)
    redirect_to loans_path, notice: "Книга выдана на 14 дней."
  rescue ActiveRecord::RecordInvalid => error
    redirect_to book_path(book), alert: error.record.errors.full_messages.to_sentence
  rescue ActiveRecord::RecordNotUnique
    redirect_to book_path(book), alert: "Эта книга уже выдана вам."
  end

  def return_book
    current_user.loans.find(params[:id]).return_book!
    redirect_to loans_path, notice: "Книга возвращена.", status: :see_other
  end
end
