require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class ControllerGenerator < Rails::Generators::NamedBase
      include LanggraphrbRails::Generators::Compatibility
      source_root File.expand_path('templates', __dir__)
      
      argument :actions, type: :array, default: [], banner: "action action"
      
      desc "Creates a controller for LanggraphRB graph interaction"
      
      def create_controller_file
        template "controller.rb", "app/controllers/#{file_name}_controller.rb"
      end
      
      def create_views
        actions.each do |action|
          template "view.html.erb", "app/views/#{file_name}/#{action}.html.erb"
        end
      end
      
      def add_routes
        route "resources :#{file_name.pluralize}, only: [#{actions.map { |a| ":#{a}" }.join(', ')}]"
      end
    end
  end
end
