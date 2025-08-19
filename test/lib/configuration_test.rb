require "test_helper"
require "langgraphrb_rails/configuration"

module LanggraphrbRails
  class ConfigurationTest < ActiveSupport::TestCase
    setup do
      # Reset configuration before each test
      @config = Configuration.new
    end

    test "default store adapter is memory" do
      assert_equal "memory", @config.store_adapter
    end

    test "can set and get store adapter" do
      @config.store_adapter = "redis"
      assert_equal "redis", @config.store_adapter
    end

    test "can set and get store options" do
      options = { url: "redis://localhost:6379/0", ttl: 3600 }
      @config.store_options = options
      assert_equal options, @config.store_options
    end

    test "can set and get observers" do
      observers = ["logger", "tracer"]
      @config.observers = observers
      assert_equal observers, @config.observers
    end

    test "create_store returns memory store by default" do
      store = @config.create_store
      assert_instance_of LangGraphRB::State::MemoryStore, store
    end

    test "create_store returns redis store when configured" do
      # Mock Redis client
      mock_redis = Minitest::Mock.new
      Redis.stub :new, mock_redis do
        @config.store_adapter = "redis"
        @config.store_options = { url: "redis://localhost:6379/0" }
        
        store = @config.create_store
        assert_instance_of LanggraphrbRails::Stores::RedisStore, store
      end
    end

    test "create_store returns active_record store when configured" do
      # Mock model class
      mock_model = Minitest::Mock.new
      
      @config.store_adapter = "active_record"
      @config.store_options = { model: mock_model }
      
      store = @config.create_store
      assert_instance_of LanggraphrbRails::Stores::ActiveRecordStore, store
    end

    test "create_store raises error for unknown adapter" do
      @config.store_adapter = "unknown"
      
      assert_raises ArgumentError do
        @config.create_store
      end
    end
  end
end
