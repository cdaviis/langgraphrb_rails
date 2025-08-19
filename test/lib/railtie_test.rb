require "test_helper"
require "langgraphrb_rails/railtie"

module LanggraphrbRails
  class RailtieTest < ActiveSupport::TestCase
    test "railtie is loaded" do
      assert_kind_of Rails::Railtie, LanggraphrbRails::Railtie
    end
    
    test "railtie includes helper in ActionView" do
      # Create a mock Rails application
      app = Class.new do
        def self.config
          @config ||= OpenStruct.new(
            autoload_paths: [],
            eager_load_paths: [],
            assets: OpenStruct.new(
              paths: []
            )
          )
        end
        
        def self.paths
          @paths ||= {
            "app/graphs" => ["app/graphs"],
            "lib/tasks" => ["lib/tasks"]
          }
        end
        
        def self.root
          Pathname.new(Dir.pwd)
        end
      end
      
      # Create a mock initializer
      initializer = LanggraphrbRails::Railtie.initializers.find { |i| i.name == "langgraphrb_rails.setup" }
      assert_not_nil initializer, "Initializer 'langgraphrb_rails.setup' not found"
      
      # Mock ActionView::Base for testing
      original_include = ActionView::Base.method(:include)
      included_modules = []
      
      ActionView::Base.define_singleton_method(:include) do |mod|
        included_modules << mod
        original_include.call(mod)
      end
      
      begin
        # Run the initializer
        initializer.run(app)
        
        # Check that the helper was included
        assert_includes included_modules, LanggraphrbRails::Helper
      ensure
        # Restore original method
        ActionView::Base.singleton_class.send(:define_method, :include, original_include)
      end
    end
    
    test "railtie adds app/graphs to autoload paths" do
      # Create a mock Rails application
      app = Class.new do
        def self.config
          @config ||= OpenStruct.new(
            autoload_paths: [],
            eager_load_paths: [],
            assets: OpenStruct.new(
              paths: []
            )
          )
        end
        
        def self.paths
          @paths ||= {
            "app/graphs" => ["app/graphs"],
            "lib/tasks" => ["lib/tasks"]
          }
        end
        
        def self.root
          Pathname.new(Dir.pwd)
        end
      end
      
      # Create a mock initializer
      initializer = LanggraphrbRails::Railtie.initializers.find { |i| i.name == "langgraphrb_rails.setup" }
      assert_not_nil initializer, "Initializer 'langgraphrb_rails.setup' not found"
      
      # Run the initializer
      initializer.run(app)
      
      # Check that app/graphs was added to autoload paths
      assert_includes app.config.autoload_paths, "app/graphs"
      assert_includes app.config.eager_load_paths, "app/graphs"
    end
    
    test "railtie adds asset paths" do
      # Create a mock Rails application
      app = Class.new do
        def self.config
          @config ||= OpenStruct.new(
            autoload_paths: [],
            eager_load_paths: [],
            assets: OpenStruct.new(
              paths: []
            )
          )
        end
        
        def self.paths
          @paths ||= {
            "app/graphs" => ["app/graphs"],
            "lib/tasks" => ["lib/tasks"]
          }
        end
        
        def self.root
          Pathname.new(Dir.pwd)
        end
      end
      
      # Create a mock initializer
      initializer = LanggraphrbRails::Railtie.initializers.find { |i| i.name == "langgraphrb_rails.assets" }
      assert_not_nil initializer, "Initializer 'langgraphrb_rails.assets' not found"
      
      # Run the initializer
      initializer.run(app)
      
      # Check that asset paths were added
      assert_equal 2, app.config.assets.paths.size
      assert_match /stylesheets/, app.config.assets.paths.first.to_s
      assert_match /javascripts/, app.config.assets.paths.last.to_s
    end
  end
end
