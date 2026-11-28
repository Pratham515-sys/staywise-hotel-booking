Rails.application.routes.draw do
  devise_for :users

  root "hotels#index"

  resources :hotels do
    resources :rooms, except: :index
  end

  resources :bookings, only: [:index, :show, :new, :create, :destroy] do
    member do
      patch :update_status
    end
  end

  namespace :admin do
    get "dashboard", to: "dashboard#index"
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
