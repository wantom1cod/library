Rails.application.routes.draw do
  root "books#index"
  get "up" => "rails/health#show", as: :rails_health_check

  resource :registration, only: %i[new create]
  resource :session, only: %i[new create destroy]
  resources :books, only: %i[index show] do
    resources :loans, only: :create
  end
  resources :loans, only: :index do
    patch :return_book, on: :member
  end

  namespace :admin do
    root "books#index"
    resources :books, except: :show
    resources :authors, except: :show
    resources :categories, except: :show
    resources :loans, only: :index do
      patch :return_book, on: :member
    end
  end
end
