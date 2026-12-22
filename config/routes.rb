Rails.application.routes.draw do
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  post "setup", to: "sessions#setup"
  delete "logout", to: "sessions#destroy"
  get "admin", to: "admin#index"
  post "admin/users", to: "admin#create"
  patch "admin/users/:login", to: "admin#update", as: :admin_user
  get "behavioral", to: "study#behavioral"
  post "locale", to: "locales#update"
  root "lessons#show"
  get "lessons/:id", to: "lessons#show", as: :lesson
  get "study", to: "study#index"
  post "study", to: "study#save"
  post "study/attempts", to: "study#attempt"
  get "study/cards/:id", to: "study#card", as: :card
  post "study/cards/:id", to: "study#practice"
  match "study/import", to: "study#preview", via: %i[get post]
  post "study/confirm", to: "study#confirm"
  post "study/live", to: "study#live"
  post "study/audio/:id", to: "study#record"
  get "study/audio/:id", to: "study#play"
  delete "study/audio/:id", to: "study#erase"
end
