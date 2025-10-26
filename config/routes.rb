Rails.application.routes.draw do
  get "bet_history/index"
  namespace :admin do
    root "dashboard#index"
    resources :promotions
    resources :events, only: [ :index, :show, :edit, :update ] do
      member do
        post :finish
        post :settle
      end
    end
    resources :bets, only: [ :index ]
    resources :users, only: [ :index, :show, :update ]
    resources :transactions, only: [ :index ]
    resources :feeds do
      member do
        post :sync
        get :test_connection
      end
    end
  end

  root "home#index"
  resources :events, only: [ :show ]
  get "bets", to: "bets#index"
  get "bet_history", to: "bet_history#index"
  get "bet_history/export", to: "bet_history#export"
  resources :transactions, only: [ :index, :new, :create ]

  resource :settings, only: [ :show, :update ]

  resource :bet_slip, only: [ :show ] do
    post :add_item
    delete :remove_item
    patch :update_stake
    patch :update_bet_type
    delete :clear
    post :place
  end

  get "up" => "rails/health#show", as: :rails_health_check
  post "live_scores/update", to: "live_scores#update"

  mount ActionCable.server => "/cable"

  namespace :api do
    resources :events, only: [ :index, :show ]
    resources :bets, only: [ :index, :create ]
  end
end
