module LanggraphrbRails
  class Engine < ::Rails::Engine
    isolate_namespace LanggraphrbRails
    
    # Add generators
    config.app_generators do |g|
      g.templates.unshift File.expand_path('../../generators/langgraph_rb/templates', __dir__)
    end
    
    initializer "langgraphrb_rails.setup" do |app|
      # Load any initializers or configuration
    end
    
    initializer "langgraphrb_rails.helpers" do |app|
      ActiveSupport.on_load(:action_view) do
        include LanggraphrbRails::Helper
      end
    end
  end
end
