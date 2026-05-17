Rails.application.routes.draw do
  devise_for :users

  root "boards#index"

  resources :boards, param: :id, only: %i[index new create show edit update destroy] do
    resources :cards, only: %i[show new create edit update destroy] do
      resource :move, only: :create, module: :cards
    end
  end

  # Webhooks — public endpoint, auth is HMAC
  post "webhooks/:board_slug", to: "webhooks#create", as: :board_webhook

  get "up" => "rails/health#show", as: :rails_health_check
end
