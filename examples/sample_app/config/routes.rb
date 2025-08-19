Rails.application.routes.draw do
  resources :rfps, only: [:create]
  resources :langgraph_runs, only: [:show] # Quick status endpoint
end
