require "test_helper"
require "langgraphrb_rails/stores/active_record"

module LanggraphrbRails
  module Stores
    class ActiveRecordStoreTest < ActiveSupport::TestCase
      class MockModel
        attr_accessor :thread_id, :state
        
        def initialize(attributes = {})
          @thread_id = attributes[:thread_id]
          @state = attributes[:state]
          @@records ||= {}
          @@records[thread_id] = self if thread_id
        end
        
        def save!
          @@records[@thread_id] = self
          true
        end
        
        def destroy
          @@records.delete(@thread_id)
          true
        end
        
        def self.find_by(conditions)
          @@records[conditions[:thread_id]]
        end
        
        def self.find_or_initialize_by(conditions)
          @@records[conditions[:thread_id]] || new(conditions)
        end
        
        def self.exists?(conditions)
          @@records.key?(conditions[:thread_id])
        end
        
        def self.find_each(&block)
          @@records.values.each(&block)
        end
        
        def self.reset!
          @@records = {}
        end
      end
      
      setup do
        MockModel.reset!
        @store = ActiveRecordStore.new(model: MockModel)
      end
      
      test "get returns nil when record does not exist" do
        assert_nil @store.get("thread123")
      end
      
      test "get returns state when record exists" do
        MockModel.new(thread_id: "thread123", state: {"foo" => "bar"})
        result = @store.get("thread123")
        assert_equal({"foo" => "bar"}, result)
      end
      
      test "put creates new record when it doesn't exist" do
        data = {"foo" => "bar"}
        result = @store.put("thread123", data)
        assert_equal data, result
        
        record = MockModel.find_by(thread_id: "thread123")
        assert_not_nil record
        assert_equal data, record.state
      end
      
      test "put updates existing record" do
        MockModel.new(thread_id: "thread123", state: {"old" => "data"})
        data = {"new" => "data"}
        result = @store.put("thread123", data)
        assert_equal data, result
        
        record = MockModel.find_by(thread_id: "thread123")
        assert_equal data, record.state
      end
      
      test "delete removes record" do
        MockModel.new(thread_id: "thread123", state: {"foo" => "bar"})
        @store.delete("thread123")
        assert_nil MockModel.find_by(thread_id: "thread123")
      end
      
      test "exists? checks if record exists" do
        assert_not @store.exists?("thread123")
        MockModel.new(thread_id: "thread123", state: {"foo" => "bar"})
        assert @store.exists?("thread123")
      end
      
      test "cleanup_expired with ttl removes expired records" do
        # Mock Rails.cache for testing
        cache_mock = Minitest::Mock.new
        Rails.stub :cache, cache_mock do
          store = ActiveRecordStore.new(model: MockModel, ttl: 3600)
          
          # Create records
          MockModel.new(thread_id: "active", state: {"foo" => "bar"})
          MockModel.new(thread_id: "expired", state: {"baz" => "qux"})
          
          # Mock cache.exist? to return true for active and false for expired
          cache_mock.expect(:exist?, true, ["mockmodel:active:expiry"])
          cache_mock.expect(:exist?, false, ["mockmodel:expired:expiry"])
          
          # Run cleanup
          store.cleanup_expired
          
          # Verify active record still exists but expired one is gone
          assert MockModel.exists?(thread_id: "active")
          assert_not MockModel.exists?(thread_id: "expired")
          
          cache_mock.verify
        end
      end
    end
  end
end
