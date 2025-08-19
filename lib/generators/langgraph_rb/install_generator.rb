require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphRb
  module Generators
    class InstallGenerator < Rails::Generators::Base
      include LanggraphRb::Generators::Compatibility
      source_root File.expand_path('install/templates', __dir__)
      
      desc "Creates LangGraphRB initializer and configuration files for your application"
      
      def copy_initializer
        template "initializer.rb", "config/initializers/langgraph_rb.rb"
      end
      
      def copy_config
        template "langgraph_rb.yml", "config/langgraph_rb.yml"
      end
      
      def create_graphs_directory
        empty_directory "app/graphs"
        template "example_graph.rb", "app/graphs/example_graph.rb"
      end
      
      def add_graphs_to_autoload_paths
        application "config.autoload_paths += %W(#{Rails.root}/app/graphs)"
      end
      
      def show_readme
        readme "README"
      end
    end
  end
end
