class Admin::AuthorsController < Admin::BaseController
  before_action :set_author, only: %i[edit update destroy]

  def index
    @authors = Author.order(:name)
  end

  def new
    @author = Author.new
  end

  def create
    @author = Author.new(author_params)
    if @author.save
      redirect_to admin_authors_path, notice: "Автор добавлен."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @author.update(author_params)
      redirect_to admin_authors_path, notice: "Автор обновлён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    deleted = @author.destroy
    redirect_to admin_authors_path, status: :see_other,
      **(deleted ? { notice: "Автор удалён." } : { alert: @author.errors.full_messages.to_sentence })
  end

  private

  def set_author
    @author = Author.find(params[:id])
  end

  def author_params
    params.require(:author).permit(:name, :biography)
  end
end
