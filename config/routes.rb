Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
resources :users, only: [:show]
 
  resources :tweets do
    resources :likes, only: [:create, :destroy]
  end
  get 'about' => 'static_pages#about'
  root "static_pages#top"
end
