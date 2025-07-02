#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
require "sidekiq/web"

# sidekiq UI, accessible to software developers only
constraints Clearance::Constraints::SignedIn.new { |u| u.is_software_developer? } do
  mount Sidekiq::Web => "/sidekiq"
end

mount Niiwin::Engine => "/niiwin"
# NOTE: The root route is handled in config/routes.rb so that it can easily be changed by AppDevelopers.

# Clearance routes
# resources :passwords, controller: "clearance/passwords", only: [:create, :new]
resource :session, controller: "sessions", only: [:create] do
  collection do
    post :dev_login
  end
end
# resources :users, controller: "clearance/users", only: [:create] do
#   resource :password, controller: "clearance/passwords", only: [:create, :edit, :update]
# end
get "/login", to: "sessions#new", as: "login"
delete "/sign_out", to: "sessions#destroy", as: "sign_out"
# get "/sign_up", to: "clearance/users#new", as: "sign_up"

get "/no_permissions", to: "application#no_permissions", as: :no_permissions

# Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
# Can be used by load balancers and uptime monitors to verify that the app is live.
get "up" => "rails/health#show"

namespace :ns_data, path: "niiwin/data" do
  root to: "base#start_page"
  # Catch all route for NsRoutes in this NiWorkspace
  get "*ns_route_sub_path",
    to: "/niiwin/ns_routes#show",
    constraints: lambda { |req| req.path.exclude? "rails/active_storage" }
end

namespace :nu_public, path: "" do
  root to: "base#start_page"
  # Catch all route for NsRoutes in this NiWorkspace
  get "*ns_route_sub_path",
    to: "/niiwin/ns_routes#show",
    constraints: lambda { |req| req.path.exclude? "rails/active_storage" }
end
