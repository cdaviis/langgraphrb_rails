require "test_helper"
require "langgraphrb_rails/engine"

module LanggraphrbRails
  class EngineTest < ActiveSupport::TestCase
    test "engine is defined" do
      assert_kind_of Rails::Engine, LanggraphrbRails::Engine
    end
    
    test "engine includes helper in ActionView" do
      # Check that the helper is included in ActionView
      assert_includes ActionView::Base.included_modules, LanggraphrbRails::Helper
    end
    
    test "engine registers asset paths" do
      # Create a mock Rails application
      app = Class.new do
        def self.config
          @config ||= OpenStruct.new(
            assets: OpenStruct.new(
              precompile: []
            )
          )
        end
      end
      
      # Create a mock initializer
      initializer = LanggraphrbRails::Engine.initializers.find { |i| i.name == "langgraphrb_rails.assets" }
      assert_not_nil initializer, "Initializer 'langgraphrb_rails.assets' not found"
      
      # Run the initializer
      initializer.run(app)
      
      # Check that assets were added to precompile list
      assert_includes app.config.assets.precompile, /langgraphrb_rails\.js$/
      assert_includes app.config.assets.precompile, /langgraphrb_rails\.css$/
    end
    
    test "engine isolates namespace" do
      assert LanggraphrbRails::Engine.isolated?
    end
    
    test "engine sets proper engine name" do
      assert_equal "langgraphrb_rails", LanggraphrbRails::Engine.engine_name
    end
    
    test "engine has proper paths" do
      engine = LanggraphrbRails::Engine.instance
      
      # Check that the engine has the expected paths
      assert engine.paths["app/assets"]
      assert engine.paths["app/assets/javascripts"]
      assert engine.paths["app/assets/stylesheets"]
      assert engine.paths["lib/tasks"]
    end
  end
end
