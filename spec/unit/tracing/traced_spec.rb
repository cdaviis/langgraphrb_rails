require 'spec_helper'
require 'langgraphrb_rails/tracing/traced'

RSpec.describe LanggraphrbRails::Tracing::Traced do
  include RailsMockHelper
  
  before(:each) do
    setup_rails_mocks
    
    # Create a test class that includes the Traced module
    @test_class = Class.new do
      include LanggraphrbRails::Tracing::Traced
      
      def process(input)
        { result: input + " processed" }
      end
      
      def node_name
        "test_node"
      end
    end
    
    # Mock LangSmith client
    @langsmith_client = double("LangSmith::Client")
    allow(@langsmith_client).to receive(:create_run)
    allow(@langsmith_client).to receive(:update_run)
    allow(LangSmith::Client).to receive(:new).and_return(@langsmith_client)
    
    # Mock configuration
    @config = double("Configuration")
    tracing_config = double("TracingConfig")
    allow(tracing_config).to receive(:enabled).and_return(true)
    allow(tracing_config).to receive(:project).and_return("test_project")
    allow(@config).to receive(:tracing).and_return(tracing_config)
    allow(LanggraphrbRails).to receive(:config).and_return(@config)
    
    # Create an instance of the test class
    @instance = @test_class.new
  end
  
  describe "#with_tracing" do
    it "traces method execution when tracing is enabled" do
      # Setup expectations
      expect(@langsmith_client).to receive(:create_run).and_return("run-123")
      expect(@langsmith_client).to receive(:update_run).with("run-123", hash_including(
        outputs: { result: "test processed" },
        end_time: an_instance_of(Time)
      ))
      
      # Call the method with tracing
      result = @instance.with_tracing("process", { input: "test" }) do |input|
        @instance.process(input)
      end
      
      # Verify the result
      expect(result).to eq({ result: "test processed" })
    end
    
    it "executes the block without tracing when tracing is disabled" do
      # Disable tracing
      allow(@config.tracing).to receive(:enabled).and_return(false)
      
      # No expectations for LangSmith client
      expect(@langsmith_client).not_to receive(:create_run)
      
      # Call the method without tracing
      result = @instance.with_tracing("process", { input: "test" }) do |input|
        @instance.process(input)
      end
      
      # Verify the result
      expect(result).to eq({ result: "test processed" })
    end
    
    it "handles errors during execution" do
      # Setup expectations
      expect(@langsmith_client).to receive(:create_run).and_return("run-123")
      expect(@langsmith_client).to receive(:update_run).with("run-123", hash_including(
        error: an_instance_of(String),
        end_time: an_instance_of(Time)
      ))
      
      # Call the method with tracing and error
      expect {
        @instance.with_tracing("process", { input: "test" }) do |_input|
          raise "Test error"
        end
      }.to raise_error("Test error")
    end
  end
  
  describe "#trace_run" do
    it "creates a LangSmith run with the correct parameters" do
      # Setup expectations
      expect(@langsmith_client).to receive(:create_run).with(
        name: "test_node.process",
        run_type: "chain",
        inputs: { input: "test" },
        start_time: an_instance_of(Time),
        extra: hash_including(thread_id: an_instance_of(String)),
        project_name: "test_project"
      ).and_return("run-123")
      
      # Call the method
      run_id = @instance.send(:trace_run, "process", { input: "test" })
      
      # Verify the result
      expect(run_id).to eq("run-123")
    end
  end
  
  describe "#update_trace_run" do
    it "updates a LangSmith run with outputs" do
      # Setup expectations
      expect(@langsmith_client).to receive(:update_run).with("run-123", hash_including(
        outputs: { result: "success" },
        end_time: an_instance_of(Time)
      ))
      
      # Call the method
      @instance.send(:update_trace_run, "run-123", { result: "success" })
    end
    
    it "updates a LangSmith run with error" do
      # Setup expectations
      error = RuntimeError.new("Test error")
      expect(@langsmith_client).to receive(:update_run).with("run-123", hash_including(
        error: "RuntimeError: Test error",
        end_time: an_instance_of(Time)
      ))
      
      # Call the method
      @instance.send(:update_trace_run, "run-123", nil, error)
    end
  end
end
