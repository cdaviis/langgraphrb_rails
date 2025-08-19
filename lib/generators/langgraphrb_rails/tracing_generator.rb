require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class TracingGenerator < Rails::Generators::Base
      include LanggraphrbRails::Generators::Compatibility
      source_root File.expand_path('templates', __dir__)
      
      desc "Creates LangSmith tracing integration for LanggraphRB"
      
      def check_langsmithrb_rails
        unless gem_available?('langsmithrb_rails')
          say "The langsmithrb_rails gem is required for tracing. Please add it to your Gemfile.", :red
          exit 1
        end
      end
      
      def create_concern_file
        template "tracing/traced.rb", "app/models/concerns/langsmith_traced.rb"
      end
      
      def update_initializer
        if File.exist?('config/initializers/langgraphrb_rails.rb')
          inject_into_file 'config/initializers/langgraphrb_rails.rb', after: "LanggraphrbRails.configure do |config|\n" do
            <<-RUBY
  # Configure LangSmith tracing
  if defined?(LangsmithrbRails) && ENV['LANGSMITH_API_KEY'].present?
    config.observers << LangsmithrbRails::Observer.new(
      api_key: ENV['LANGSMITH_API_KEY'],
      project_name: ENV.fetch('LANGSMITH_PROJECT', 'langgraph-rails')
    )
  end
            RUBY
          end
        else
          say "Initializer not found. Please run the install generator first.", :red
        end
      end
      
      def add_environment_variables
        append_to_file '.env.sample' do
          <<-ENV

# LangSmith Tracing (optional)
# LANGSMITH_API_KEY=your_api_key_here
# LANGSMITH_PROJECT=your_project_name
          ENV
        end unless File.exist?('.env.sample')
      end
      
      private
      
      def gem_available?(name)
        Gem::Specification.find_by_name(name)
      rescue Gem::LoadError
        false
      rescue
        Gem.available?(name)
      end
    end
  end
end
