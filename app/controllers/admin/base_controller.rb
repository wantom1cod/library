class Admin::BaseController < ApplicationController
  before_action :require_login
  before_action :require_admin

  private

  def require_admin
    render plain: "Доступ разрешён только администратору.", status: :forbidden unless current_user&.admin?
  end
end
