Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  devise_for :users, controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations",
    omniauth_callbacks: "users/omniauth_callbacks"
  }

  # Root
  authenticated :user do
    root to: "dashboard#index", as: :authenticated_root
  end

  unauthenticated do
    root to: "home#index"
  end

  # Families
  resources :families do
    resources :family_memberships
    resources :family_codes, only: %i[index new create destroy]

    # NEW: owner controls for the public link (family_share_path)
    resource :share, controller: "family_shares", only: %i[create update destroy]

    member do
      get :activity_feed
    end
  end

  # NEW: public, read-only family tree (public_family_tree_url)
  get "share/:token", to: "public_family_trees#show",
                      as: :public_family_tree,
                      constraints: { token: /[A-Za-z0-9_-]+/ }

  resources :activities, only: :index
  resources :friendships, only: %i[new create destroy]
  resources :relationships, only: %i[new create destroy]
  resources :user_profiles

  # Users
  resources :users do
    resources :user_partners, only: %i[new create]
    resources :invitations, only: %i[new create] do
      delete :cancel, on: :collection
    end
    resources :life_activities, only: %i[index new create edit update destroy]
  end

  get   "identification", to: "identification#edit",   as: :edit_identification
  patch "identification", to: "identification#update", as: :update_identification

  scope "/invitations/:token" do
    get   "accept", to: "accept_invitations#edit",   as: :accept_invitation
    patch "accept", to: "accept_invitations#update", as: :update_invitation
  end

  # Search
  get "search/users",          to: "user_search#index"
  get "search/gameroom_users", to: "user_search#gameroom_index"

  # Chat and calls
  resources :chatrooms, only: %i[index show destroy] do
    resources :messages, only: %i[index create] do
      get :poll, on: :collection
    end
    resources :calls, only: :create

    member do
      post  :invite_member
      patch :toggle_hidden, controller: "chatroom_memberships"
      patch :toggle_blur,   controller: "chatroom_memberships"
    end
  end

  resources :messages, only: :destroy
  resources :calls, only: %i[index create destroy]

  # Notifications
  post "notifications/accept_chatroom_invite",
       to: "notifications#accept_chatroom_invite", as: :accept_chatroom_invite_notifications
  post "notifications/reject_chatroom_invite",
       to: "notifications#reject_chatroom_invite", as: :reject_chatroom_invite_notifications

  resources :notifications, only: %i[index destroy] do
    collection do
      patch :mark_all_read
      post  :invite_to_chat
      post  :accept_chat_invite
      post  :reject_chat_invite
    end

    member do
      patch :mark_read
    end
  end

  # Settings
  get   "settings/privacy", to: "settings#privacy",        as: :privacy_settings
  patch "settings/privacy", to: "settings#update_privacy", as: :update_privacy_settings

  # Games
  resources :game_sessions, only: %i[index show create destroy] do
    member do
      post :accept
      post :decline
      post :move
      post :cancel
    end
  end

  # System
  get "up" => "rails/health#show", as: :rails_health_check
  get "/sitemap.xml", to: "sitemaps#show", defaults: { format: "xml" }
  mount ActionCable.server => "/cable"
end
