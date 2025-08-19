require 'langgraph_rb'

module LanggraphrbRails
  # Test helper module for LanggraphRB Rails integration
  module TestHelper
    # Create a memory store for testing
    def with_memory_store
      original_store = LanggraphrbRails.configuration.store_adapter
      original_options = LanggraphrbRails.configuration.store_options
      
      begin
        # Set memory store for testing
        LanggraphrbRails.configure_store do |config|
          config.adapter = :memory
          config.options = {}
        end
        
        # Execute the block with memory store
        yield
      ensure
        # Restore original store configuration
        LanggraphrbRails.configure_store do |config|
          config.adapter = original_store
          config.options = original_options
        end
      end
    end
    
    # Create a test store with the specified adapter
    def with_store(adapter, options = {})
      original_store = LanggraphrbRails.configuration.store_adapter
      original_options = LanggraphrbRails.configuration.store_options
      
      begin
        # Set specified store for testing
        LanggraphrbRails.configure_store do |config|
          config.adapter = adapter
          config.options = options
        end
        
        # Execute the block with the specified store
        yield
      ensure
        # Restore original store configuration
        LanggraphrbRails.configure_store do |config|
          config.adapter = original_store
          config.options = original_options
        end
      end
    end
    
    # Mock a graph for testing
    def mock_graph(nodes = {}, edges = {}, entry_point = nil)
      Class.new do
        include LangGraphRB::Graph
        
        define_singleton_method(:define_nodes) do
          nodes
        end
        
        define_singleton_method(:define_edges) do
          edges
        end
        
        define_singleton_method(:build) do
          LangGraphRB::Graph.build(
            nodes: define_nodes,
            edges: define_edges,
            entry_point: entry_point || nodes.keys.first
          )
        end
        
        define_singleton_method(:instance) do
          @instance ||= build
        end
        
        define_singleton_method(:invoke) do |input, options = {}|
          state = { input: input }
          context = options[:context] || {}
          store = options[:store] || LanggraphrbRails.create_store
          thread_id = options[:thread_id] || SecureRandom.hex(8)
          
          result = instance.invoke(
            state,
            context: context,
            store: store,
            thread_id: thread_id
          )
          
          result.merge(thread_id: thread_id)
        end
        
        define_singleton_method(:stream) do |input, options = {}, &block|
          state = { input: input }
          context = options[:context] || {}
          store = options[:store] || LanggraphrbRails.create_store
          thread_id = options[:thread_id] || SecureRandom.hex(8)
          
          instance.stream(
            state,
            context: context,
            store: store,
            thread_id: thread_id
          ) do |step|
            block.call(step.merge(thread_id: thread_id))
          end
        end
      end
    end
    
    # Create a test graph with a simple echo node
    def create_echo_graph
      mock_graph(
        {
          echo: ->(state, _context) {
            state.merge(response: "Echo: #{state[:input]}")
          }
        },
        {
          echo: :END
        },
        :echo
      )
    end
  end
end
