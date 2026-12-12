Rails.application.routes.draw do
  devise_for :users
  resources :users, only: [:show]

  resources :tweets do
    resources :likes, only: [:create, :destroy]
  end
  get 'about' => 'static_pages#about'
  root "tweets#index"
end