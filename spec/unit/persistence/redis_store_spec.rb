require 'spec_helper'
require 'langgraphrb_rails/persistence/redis_store'

RSpec.describe LanggraphrbRails::Persistence::RedisStore do
  include RailsMockHelper
  
  before(:each) do
    setup_rails_mocks
    
    # Mock Redis
    @redis = double("Redis")
    allow(Redis).to receive(:new).and_return(@redis)
    
    @thread_id = "test-thread-123"
    @store = described_class.new
  end
  
  describe "#get" do
    it "returns nil when no data exists" do
      allow(@redis).to receive(:get).with("langgraph:#{@thread_id}").and_return(nil)
      
      expect(@store.get(@thread_id)).to be_nil
    end
    
    it "returns parsed JSON when data exists" do
      json_data = '{"key":"value","nested":{"data":true}}'
      allow(@redis).to receive(:get).with("langgraph:#{@thread_id}").and_return(json_data)
      
      result = @store.get(@thread_id)
      expect(result).to eq({ "key" => "value", "nested" => { "data" => true } })
    end
    
    it "handles empty JSON object" do
      allow(@redis).to receive(:get).with("langgraph:#{@thread_id}").and_return('{}')
      
      result = @store.get(@thread_id)
      expect(result).to eq({})
    end
  end
  
  describe "#set" do
    it "stores JSON data with the correct key" do
      state = { "test" => "data", "nested" => { "value" => 123 } }
      
      expect(@redis).to receive(:set).with(
        "langgraph:#{@thread_id}",
        anything
      ) do |key, json_string|
        # Verify the JSON string can be parsed back to the original object
        parsed = JSON.parse(json_string)
        expect(parsed).to eq(state)
        "OK"
      end
      
      @store.set(@thread_id, state)
    end
    
    it "sets expiration when expires_in is provided" do
      state = { "test" => "data" }
      
      expect(@redis).to receive(:set).with(
        "langgraph:#{@thread_id}",
        anything,
        ex: 3600
      ).and_return("OK")
      
      @store.set(@thread_id, state, expires_in: 3600)
    end
  end
  
  describe "#update_metadata" do
    it "stores metadata with the correct key" do
      metadata = { 
        graph: "TestGraph", 
        current_node: "TestNode", 
        status: "running",
        context: { user_id: 123 }
      }
      
      expect(@redis).to receive(:set).with(
        "langgraph:metadata:#{@thread_id}",
        anything
      ) do |key, json_string|
        # Verify the JSON string can be parsed back to the original object
        parsed = JSON.parse(json_string)
        expect(parsed["graph"]).to eq("TestGraph")
        expect(parsed["current_node"]).to eq("TestNode")
        expect(parsed["status"]).to eq("running")
        expect(parsed["context"]).to eq({ "user_id" => 123 })
        "OK"
      end
      
      @store.update_metadata(@thread_id, metadata)
    end
    
    it "sets expiration when expires_at is provided" do
      metadata = { graph: "TestGraph" }
      expires_at = Time.now + 3600
      
      expect(@redis).to receive(:set).with(
        "langgraph:metadata:#{@thread_id}",
        anything,
        ex: an_instance_of(Integer)
      ).and_return("OK")
      
      @store.update_metadata(@thread_id, metadata, expires_at: expires_at)
    end
  end
  
  describe "#delete" do
    it "deletes both state and metadata keys" do
      expect(@redis).to receive(:del).with("langgraph:#{@thread_id}").and_return(1)
      expect(@redis).to receive(:del).with("langgraph:metadata:#{@thread_id}").and_return(1)
      
      @store.delete(@thread_id)
    end
  end
end
