require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphRb
  module Generators
    class ControllerGenerator < Rails::Generators::NamedBase
      include LanggraphRb::Generators::Compatibility
      source_root File.expand_path('controller/templates', __dir__)
      
      desc "Creates a new controller for LangGraphRB interactions"
      
      argument :actions, type: :array, default: [], banner: "action action"
      
      def create_controller_file
        template "controller.rb", File.join("app/controllers", "#{file_name}_controller.rb")
      end
      
      def create_views
        actions.each do |action|
          template "view.html.erb", File.join("app/views", file_name, "#{action}.html.erb")
        end
      end
      
      def add_routes
        route "resources :#{file_name}, only: [:index, :create, :show] do\n" +
              "    collection do\n" +
              "      get :stream\n" +
              "    end\n" +
              "  end"
      end
      
      private
      
      def graph_class_name
        "#{class_name.singularize}Graph"
      end
    end
  end
end
