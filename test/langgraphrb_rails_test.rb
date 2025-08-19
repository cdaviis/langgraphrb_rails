require "test_helper"

class LanggraphrbRailsTest < ActiveSupport::TestCase
  test "it has a version number" do
    assert LanggraphrbRails::VERSION
  end
  
  test "version_info returns expected values" do
    info = LanggraphrbRails.version_info
    
    assert_equal LanggraphrbRails::VERSION, info[:version]
    assert_equal LanggraphrbRails::LANGGRAPH_RB_MIN_VERSION, info[:langgraph_rb_min_version]
    assert_equal LanggraphrbRails::RAILS_MIN_VERSION, info[:rails_min_version]
  end
  
  test "create_store returns a store based on configuration" do
    # Test with default configuration
    store = LanggraphrbRails.create_store
    assert_instance_of LangGraphRB::State::MemoryStore, store
    
    # Test with custom configuration
    original_config = LanggraphrbRails.configuration
    begin
      config = LanggraphrbRails::Configuration.new
      config.store_adapter = "memory"
      LanggraphrbRails.configuration = config
      
      store = LanggraphrbRails.create_store
      assert_instance_of LangGraphRB::State::MemoryStore, store
    ensure
      LanggraphrbRails.configuration = original_config
    end
  end
  
  test "configure yields configuration" do
    original_config = LanggraphrbRails.configuration
    begin
      LanggraphrbRails.configure do |config|
        config.store_adapter = "memory"
        config.store_options = { ttl: 3600 }
      end
      
      assert_equal "memory", LanggraphrbRails.configuration.store_adapter
      assert_equal({ ttl: 3600 }, LanggraphrbRails.configuration.store_options)
    ensure
      LanggraphrbRails.configuration = original_config
    end
  end
  
  test "configure_store configures store settings" do
    original_config = LanggraphrbRails.configuration
    begin
      LanggraphrbRails.configure_store do |config|
        config.adapter = "memory"
        config.options = { ttl: 7200 }
      end
      
      assert_equal "memory", LanggraphrbRails.configuration.store_adapter
      assert_equal({ ttl: 7200 }, LanggraphrbRails.configuration.store_options)
    ensure
      LanggraphrbRails.configuration = original_config
    end
  end
  
  test "configure_observers configures observer settings" do
    original_config = LanggraphrbRails.configuration
    begin
      observers = []
      LanggraphrbRails.configure_observers do |obs|
        observers << "logger"
        observers << "tracer"
      end
      
      assert_equal ["logger", "tracer"], observers
    ensure
      LanggraphrbRails.configuration = original_config
    end
  end
end
