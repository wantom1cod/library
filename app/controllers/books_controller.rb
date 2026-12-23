
class BooksController < ApplicationController
  def index
    @categories = Category.order(:name)
    @books = Book.includes(:author, :category).order(:title)
    @query = params[:q].to_s.strip.first(100)
    if @query.present?
      @books = @books.where("title_normalized LIKE ?", "%#{Book.sanitize_sql_like(@query.downcase)}%")
    end
    @books = @books.where(category_id: params[:category_id]) if params[:category_id].present?
    @page = [ params[:page].to_i, 1 ].max
    @has_next = @books.offset(@page * 12).exists?
    @books = @books.limit(12).offset((@page - 1) * 12)
  end

  def show
    @book = Book.find(params[:id])
    @active_loan = current_user&.loans&.active&.find_by(book: @book)
  end
end
