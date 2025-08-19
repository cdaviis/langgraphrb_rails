require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class InstallGenerator < Rails::Generators::Base
      include LanggraphrbRails::Generators::Compatibility
      source_root File.expand_path('templates', __dir__)
      
      desc "Creates a LanggraphRB initializer and configuration file for your application"
      
      def create_initializer_file
        template "initializer.rb", "config/initializers/langgraphrb_rails.rb"
      end
      
      def create_config_file
        template "config.yml", "config/langgraphrb_rails.yml"
      end
      
      def create_graphs_directory
        empty_directory "app/langgraphs"
        empty_directory "app/langgraphs/nodes"
      end
      
      def add_graphs_to_autoload_paths
        application "config.autoload_paths += %W(#{Rails.root}/app/langgraphs)"
        application "config.autoload_paths += %W(#{Rails.root}/app/langgraphs/nodes)"
      end
      
      def create_example_graph
        template "example_graph.rb", "app/langgraphs/example_graph.rb"
      end
    end
  end
end
