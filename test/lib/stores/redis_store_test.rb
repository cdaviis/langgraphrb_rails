require "test_helper"
require "langgraphrb_rails/stores/redis"

module LanggraphrbRails
  module Stores
    class RedisStoreTest < ActiveSupport::TestCase
      setup do
        # Mock Redis client for testing
        @mock_redis = Minitest::Mock.new
        @store = RedisStore.new(client: @mock_redis)
      end

      test "get returns nil when key does not exist" do
        @mock_redis.expect(:get, nil, ["langgraph_rb:thread123"])
        assert_nil @store.get("thread123")
        @mock_redis.verify
      end

      test "get returns parsed JSON when key exists" do
        @mock_redis.expect(:get, '{"foo":"bar"}', ["langgraph_rb:thread123"])
        result = @store.get("thread123")
        assert_equal({"foo" => "bar"}, result)
        @mock_redis.verify
      end

      test "put stores serialized JSON" do
        data = {"foo" => "bar"}
        @mock_redis.expect(:set, "OK", ["langgraph_rb:thread123", '{"foo":"bar"}', {ex: nil}])
        result = @store.put("thread123", data)
        assert_equal data, result
        @mock_redis.verify
      end

      test "put with ttl sets expiration" do
        store = RedisStore.new(client: @mock_redis, ttl: 3600)
        data = {"foo" => "bar"}
        @mock_redis.expect(:set, "OK", ["langgraph_rb:thread123", '{"foo":"bar"}', {ex: 3600}])
        result = store.put("thread123", data)
        assert_equal data, result
        @mock_redis.verify
      end

      test "delete removes key" do
        @mock_redis.expect(:del, 1, ["langgraph_rb:thread123"])
        @store.delete("thread123")
        @mock_redis.verify
      end

      test "exists? checks if key exists" do
        @mock_redis.expect(:exists?, true, ["langgraph_rb:thread123"])
        assert @store.exists?("thread123")
        @mock_redis.verify
      end
    end
  end
end
