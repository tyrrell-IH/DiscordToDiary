Rails.application.routes.draw do
  resources :users, only: [ :index ] do
    patch :update, on: :collection

    resources :diaries, only: [ :index ]
  end

  resources :diaries, only: [ :show, :update ]
  resources :diary_entries, only: [ :edit, :update, :destroy ]

  root "home#index"

  get "/login", to: "sessions#new", as: "login"
  delete "/logout", to: "sessions#destroy", as: "logout"

  get "auth/discord/callback", to: "sessions#create"
  get "auth/failure", to: "sessions#failure"
end
