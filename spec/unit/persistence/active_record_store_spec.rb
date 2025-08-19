require 'spec_helper'
require 'langgraphrb_rails/persistence/active_record_store'

RSpec.describe LanggraphrbRails::Persistence::ActiveRecordStore do
  include RailsMockHelper
  
  before(:each) do
    setup_rails_mocks
    
    # Mock the LanggraphRun model
    langgraph_run_class = class_double("LanggraphRun")
    stub_const("LanggraphRun", langgraph_run_class)
    
    # Mock model methods
    allow(langgraph_run_class).to receive(:find_by).and_return(nil)
    allow(langgraph_run_class).to receive(:create).and_return(mock_langgraph_run)
    allow(langgraph_run_class).to receive(:where).and_return([mock_langgraph_run])
    
    @thread_id = "test-thread-123"
    @graph_name = "TestGraph"
    @store = described_class.new
  end
  
  describe "#get" do
    it "returns nil when no run exists" do
      expect(@store.get(@thread_id)).to be_nil
    end
    
    it "returns the run state when it exists" do
      run = mock_langgraph_run(state: { key: "value" })
      allow(LanggraphRun).to receive(:find_by).and_return(run)
      
      result = @store.get(@thread_id)
      expect(result).to eq({ key: "value" })
    end
  end
  
  describe "#set" do
    it "creates a new run when none exists" do
      state = { test: "data" }
      expect(LanggraphRun).to receive(:create).with(
        hash_including(
          thread_id: @thread_id,
          state: state
        )
      )
      
      @store.set(@thread_id, state)
    end
    
    it "updates an existing run" do
      run = mock_langgraph_run
      allow(LanggraphRun).to receive(:find_by).and_return(run)
      
      state = { updated: "state" }
      expect(run).to receive(:update).with(hash_including(state: state))
      
      @store.set(@thread_id, state)
    end
  end
  
  describe "#update_metadata" do
    it "updates run metadata" do
      run = mock_langgraph_run
      allow(LanggraphRun).to receive(:find_by).and_return(run)
      
      metadata = { 
        graph: "UpdatedGraph", 
        current_node: "TestNode", 
        status: "running",
        context: { user_id: 123 }
      }
      
      expect(run).to receive(:update).with(
        hash_including(
          graph: "UpdatedGraph",
          current_node: "TestNode",
          status: LanggraphRun.statuses[:running],
          context: { user_id: 123 }
        )
      )
      
      @store.update_metadata(@thread_id, metadata)
    end
  end
  
  private
  
  def mock_langgraph_run(state: {}, context: {}, status: :pending)
    run = double("LanggraphRun")
    allow(run).to receive(:thread_id).and_return(@thread_id)
    allow(run).to receive(:graph).and_return(@graph_name)
    allow(run).to receive(:state).and_return(state)
    allow(run).to receive(:context).and_return(context)
    allow(run).to receive(:status).and_return(status)
    allow(run).to receive(:update).and_return(true)
    
    # Mock class methods on instance for convenience
    allow(run).to receive(:class).and_return(LanggraphRun)
    allow(run.class).to receive(:statuses).and_return({
      pending: 0,
      running: 1,
      completed: 2,
      failed: 3
    })
    
    run
  end
end
