Rails.application.routes.draw do
  root "lessons#show"
  get "lessons/:id", to: "lessons#show", as: :lesson
  get "study", to: "study#index"
  post "study", to: "study#save"
  post "study/attempts", to: "study#attempt"
  get "study/cards/:id", to: "study#card", as: :card
  post "study/cards/:id", to: "study#practice"
  post "study/import", to: "study#preview"
  post "study/confirm", to: "study#confirm"
  post "study/live", to: "study#live"
  post "study/audio/:id", to: "study#record"
  get "study/audio/:id", to: "study#play"
  delete "study/audio/:id", to: "study#erase"
end
