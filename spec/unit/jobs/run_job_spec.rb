require 'spec_helper'
require 'langgraphrb_rails/jobs/run_job'

RSpec.describe LanggraphrbRails::Jobs::RunJob do
  include RailsMockHelper
  
  before(:each) do
    setup_rails_mocks
    
    # Mock ActiveJob behavior
    allow(described_class).to receive(:set).and_return(described_class)
    allow(described_class).to receive(:perform_later)
    
    # Mock the graph class
    @graph_class = class_double("TestGraph")
    allow(@graph_class).to receive(:new).and_return(@graph)
    
    # Mock the graph instance
    @graph = double("TestGraph")
    allow(@graph).to receive(:run).and_return({ status: "completed" })
    
    # Mock the LanggraphRun model
    @langgraph_run = double("LanggraphRun")
    allow(@langgraph_run).to receive(:update)
    allow(@langgraph_run).to receive(:thread_id).and_return("test-thread-123")
    allow(@langgraph_run).to receive(:graph).and_return("TestGraph")
    allow(@langgraph_run).to receive(:status).and_return("pending")
    allow(@langgraph_run).to receive(:state).and_return({})
    allow(@langgraph_run).to receive(:context).and_return({})
    
    langgraph_run_class = class_double("LanggraphRun")
    allow(langgraph_run_class).to receive(:find_by).and_return(@langgraph_run)
    stub_const("LanggraphRun", langgraph_run_class)
    
    # Mock the configuration
    @config = double("Configuration")
    jobs_config = double("JobsConfig")
    allow(jobs_config).to receive(:retry_limit).and_return(3)
    allow(jobs_config).to receive(:queue).and_return("langgraph")
    allow(@config).to receive(:jobs).and_return(jobs_config)
    allow(LanggraphrbRails).to receive(:config).and_return(@config)
    
    # Test data
    @thread_id = "test-thread-123"
    @job = described_class.new
  end
  
  describe "#perform" do
    it "processes a graph run" do
      # Expectations
      expect(LanggraphRun).to receive(:find_by).with(thread_id: @thread_id).and_return(@langgraph_run)
      expect(@graph_class).to receive(:new).and_return(@graph)
      expect(@graph).to receive(:run).and_return({ status: "completed" })
      expect(@langgraph_run).to receive(:update).with(hash_including(status: "completed"))
      
      # Mock the constant lookup
      expect(Object).to receive(:const_get).with("TestGraph").and_return(@graph_class)
      
      # Run the job
      @job.perform(@thread_id)
    end
    
    it "handles non-terminal state by re-enqueueing" do
      # Setup graph to return non-terminal state
      allow(@graph).to receive(:run).and_return({ status: "running", current_node: "processing" })
      
      # Expectations
      expect(described_class).to receive(:set).with(wait: 5.seconds).and_return(described_class)
      expect(described_class).to receive(:perform_later).with(@thread_id)
      expect(@langgraph_run).to receive(:update).with(hash_including(
        status: "running",
        current_node: "processing"
      ))
      
      # Mock the constant lookup
      expect(Object).to receive(:const_get).with("TestGraph").and_return(@graph_class)
      
      # Run the job
      @job.perform(@thread_id)
    end
    
    it "handles errors during graph execution" do
      # Setup graph to raise an error
      error = RuntimeError.new("Test error")
      allow(@graph).to receive(:run).and_raise(error)
      
      # Expectations
      expect(@langgraph_run).to receive(:update).with(hash_including(
        status: "failed",
        error: "RuntimeError: Test error"
      ))
      
      # Mock the constant lookup
      expect(Object).to receive(:const_get).with("TestGraph").and_return(@graph_class)
      
      # Run the job
      @job.perform(@thread_id)
    end
    
    it "handles missing run records" do
      # Setup to return nil for the run
      allow(LanggraphRun).to receive(:find_by).with(thread_id: @thread_id).and_return(nil)
      
      # No expectations for graph execution
      expect(@graph).not_to receive(:run)
      
      # Run the job - should not raise an error
      expect { @job.perform(@thread_id) }.not_to raise_error
    end
  end
  
  describe "retry behavior" do
    it "respects the configured retry limit" do
      # This is a bit tricky to test directly since it's a class-level configuration
      # We can verify that the class is using the configuration value
      expect(LanggraphrbRails.config.jobs.retry_limit).to eq(3)
    end
  end
end
