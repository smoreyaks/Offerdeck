Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Sign-in and sessions (Login plan). Every other route needs a session.
  get    "session",   to: "sessions#show"
  post   "session",   to: "sessions#create"
  delete "session",   to: "sessions#destroy"
  post   "signup",    to: "signups#create"
  post   "passwords", to: "passwords#create"
  patch  "passwords", to: "passwords#update"

  # The hidden admin page (admin flag only; anyone else gets a 404)
  namespace :admin do
    get   "invites",         to: "invites#index"
    post  "invites",         to: "invites#create"
    get   "users",           to: "users#index"
    patch "users/:id/unlock", to: "users#unlock"
    get   "sign_in_events",  to: "sign_in_events#index"
  end

  # Search page
  get  "jobs/search",          to: "jobs#search"
  post "jobs/saveAll",         to: "jobs#save_all"
  post "jobs/refreshListings", to: "jobs#refresh_listings"

  # Edit page
  get  "jobs/savedList",       to: "jobs#saved_list"
  get  "resumes/savedList",    to: "resumes#saved_list"
  post "resume/upload",        to: "resumes#upload"
  get  "resumes/:id/file",     to: "resumes#file"
  get  "cover/savedList",      to: "cover#saved_list"
  post "cover/upload",         to: "cover#upload"
  get  "cover/:id/file",       to: "cover#file"
  post "compare",              to: "compare#create"
  post "applications/save",    to: "applications#create"

  # Tracking page
  get   "tracking",            to: "tracking#index"
  patch "tracking/rowSave",    to: "tracking#row_save"
  patch "tracking/saveAll",    to: "tracking#save_all"

  # Config
  get   "config",              to: "config#show"
  patch "config/saveAll",      to: "config#save_all"
end
