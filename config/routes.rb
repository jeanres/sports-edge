Rails.application.routes.draw do
  namespace :admin do
    root "dashboard#index"
    resources :events, only: [ :index ]
    resources :bets, only: [ :index ]
    resources :users, only: [ :index ]
  end

  root "home#index"
  resources :events, only: [ :show ]
  get "bets", to: "bets#index"
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    resources :events, only: [ :index, :show ]
    resources :bets, only: [ :index, :create ]
  end
end
