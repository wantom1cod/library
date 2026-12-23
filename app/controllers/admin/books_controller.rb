class Admin::BooksController < Admin::BaseController
  before_action :set_book, only: %i[edit update destroy]

  def index
    @books = Book.includes(:author, :category).order(:title)
  end

  def new
    @book = Book.new(copies_count: 1, published_year: Date.current.year)
  end

  def create
    @book = Book.new(book_params)
    if @book.save
      redirect_to admin_books_path, notice: "Книга добавлена."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    saved = @book.with_lock { @book.update(book_params) }
    if saved
      redirect_to admin_books_path, notice: "Книга обновлена."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Shares the checkout lock so a concurrent loan cannot race with deletion.
    destroyed = @book.with_lock { @book.destroy }
    redirect_to admin_books_path, status: :see_other,
      **(destroyed ? { notice: "Книга удалена." } : { alert: @book.errors.full_messages.to_sentence })
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :isbn, :description, :published_year, :copies_count, :author_id, :category_id)
  end
end
