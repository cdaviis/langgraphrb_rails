require 'rails_helper'
require 'langgraphrb_rails/test_helper'

RSpec.describe LanggraphrbRails::TestHelper do
  # Create a test class that includes the helper
  let(:test_class) do
    Class.new do
      include LanggraphrbRails::TestHelper
    end
  end
  
  let(:test_instance) { test_class.new }
  
  describe '#with_memory_store' do
    it 'temporarily sets the store to memory store' do
      original_config = LanggraphrbRails.configuration
      
      # Set a non-memory store
      custom_config = LanggraphrbRails::Configuration.new
      custom_config.store_adapter = 'redis'
      LanggraphrbRails.configuration = custom_config
      
      # Run the test with memory store
      test_instance.with_memory_store do
        expect(LanggraphrbRails.configuration.store_adapter).to eq('memory')
      end
      
      # Check that the original config is restored
      expect(LanggraphrbRails.configuration.store_adapter).to eq('redis')
      
      # Restore original config
      LanggraphrbRails.configuration = original_config
    end
    
    it 'yields to the block' do
      block_called = false
      test_instance.with_memory_store do
        block_called = true
      end
      expect(block_called).to be true
    end
  end
  
  describe '#with_store' do
    it 'temporarily sets the store configuration' do
      original_config = LanggraphrbRails.configuration
      
      # Run the test with custom store
      test_instance.with_store(adapter: 'redis', options: { url: 'redis://localhost:6379/0' }) do
        expect(LanggraphrbRails.configuration.store_adapter).to eq('redis')
        expect(LanggraphrbRails.configuration.store_options).to eq({ url: 'redis://localhost:6379/0' })
      end
      
      # Check that the original config is restored
      expect(LanggraphrbRails.configuration).to eq(original_config)
    end
  end
  
  describe '#mock_graph' do
    it 'creates a graph class with the specified name' do
      graph_class = test_instance.mock_graph('TestGraph')
      
      expect(graph_class.name).to eq('TestGraph')
      expect(graph_class).to respond_to(:invoke)
      expect(graph_class).to respond_to(:stream)
    end
    
    it 'allows customizing node behavior' do
      graph_class = test_instance.mock_graph('CustomGraph', nodes: {
        'input' => ->(state, input) { { output: "Input: #{input}" } },
        'process' => ->(state, input) { { output: "Processed: #{input[:output]}" } }
      })
      
      result = graph_class.invoke('test')
      expect(result[:output]).to eq('Processed: Input: test')
    end
    
    it 'allows customizing edges' do
      graph_class = test_instance.mock_graph('EdgeGraph', nodes: {
        'input' => ->(state, input) { { output: "Input: #{input}" } },
        'process' => ->(state, input) { { output: "Processed: #{input[:output]}" } },
        'output' => ->(state, input) { { final: input[:output] } }
      }, edges: {
        'input' => 'output'  # Skip the process node
      })
      
      result = graph_class.invoke('test')
      expect(result[:final]).to eq('Input: test')
    end
  end
  
  describe '#echo_graph' do
    it 'creates a simple echo graph' do
      graph_class = test_instance.echo_graph('EchoGraph')
      
      result = graph_class.invoke('hello')
      expect(result[:response]).to eq('hello')
    end
    
    it 'supports streaming' do
      graph_class = test_instance.echo_graph('StreamEchoGraph')
      
      steps = []
      graph_class.stream('hello') do |step|
        steps << step
      end
      
      expect(steps.size).to eq(1)
      expect(steps.first[:response]).to eq('hello')
      expect(steps.first[:completed]).to be true
    end
  end
end
