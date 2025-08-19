require 'rails'
require 'langgraphrb_rails/helper'
require 'yaml'

module LanggraphrbRails
  class Railtie < Rails::Railtie
    initializer "langgraphrb_rails.configure_rails_initialization" do
      # Load configuration from config/langgraph_rb.yml if it exists
      config_file = Rails.root.join('config', 'langgraph_rb.yml')
      if File.exist?(config_file)
        # Use safe_load for better security and compatibility with newer Ruby/Rails
        config = YAML.safe_load(ERB.new(File.read(config_file)).result, aliases: true)[Rails.env]
        LanggraphrbRails.configure do |c|
          config&.each do |key, value|
            c.send("#{key}=", value) if c.respond_to?("#{key}=")
          end
        end
      end
    end
    
    # Include helpers in views - compatible with all Rails versions
    initializer "langgraphrb_rails.view_helpers" do
      ActiveSupport.on_load(:action_view) do
        include LanggraphrbRails::Helper
      end
    end
    
    # Add asset paths with compatibility for Rails 7.1+ and 8.x
    initializer "langgraphrb_rails.assets" do |app|
      if app.config.respond_to?(:assets)
        stylesheets_path = File.expand_path("../../app/assets/stylesheets", __dir__)
        javascripts_path = File.expand_path("../../app/assets/javascripts", __dir__)
        
        # Add paths to assets if the assets configuration exists
        if app.config.assets.respond_to?(:paths)
          app.config.assets.paths << stylesheets_path
          app.config.assets.paths << javascripts_path
        end
        
        # Handle precompilation for different Rails versions
        if app.config.assets.respond_to?(:precompile)
          app.config.assets.precompile += %w(langgraphrb_rails.css langgraphrb_rails.js)
        end
      end
    end
    
    # Add rake tasks with better error handling
    rake_tasks do
      rake_file = File.expand_path("../../tasks/langgraphrb_rails_tasks.rake", __dir__)
      if File.exist?(rake_file)
        load rake_file
      end
    end
  end
end
