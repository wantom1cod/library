class Admin::LoansController < Admin::BaseController
  def index
    @loans = Loan.includes(:book, :user).order(created_at: :desc)
  end

  def return_book
    Loan.find(params[:id]).return_book!
    redirect_to admin_loans_path, notice: "Возврат зарегистрирован.", status: :see_other
  end
end
