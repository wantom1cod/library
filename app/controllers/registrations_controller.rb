class RegistrationsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(params.require(:user).permit(:name, :email, :password, :password_confirmation))
    if @user.save
      reset_session
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Добро пожаловать в библиотеку!"
    else
      render :new, status: :unprocessable_entity
    end
  end
end
