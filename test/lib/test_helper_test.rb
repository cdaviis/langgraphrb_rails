require "test_helper"
require "langgraphrb_rails/test_helper"

module LanggraphrbRails
  class TestHelperTest < ActiveSupport::TestCase
    include LanggraphrbRails::TestHelper
    
    test "with_memory_store provides a memory store" do
      with_memory_store do
        store = LanggraphrbRails.create_store
        assert_instance_of LangGraphRB::Stores::MemoryStore, store
      end
    end
    
    test "with_store provides a specified store" do
      with_store(:memory) do
        store = LanggraphrbRails.create_store
        assert_instance_of LangGraphRB::Stores::MemoryStore, store
      end
    end
    
    test "mock_graph creates a functional graph" do
      graph = mock_graph(
        {
          test_node: ->(state, _context) {
            state.merge(response: "Test response")
          }
        },
        {
          test_node: :END
        },
        :test_node
      )
      
      result = graph.invoke("test input")
      
      assert_equal "Test response", result[:response]
      assert_not_nil result[:thread_id]
    end
    
    test "create_echo_graph creates a functional echo graph" do
      graph = create_echo_graph
      
      result = graph.invoke("hello")
      
      assert_equal "Echo: hello", result[:response]
      assert_not_nil result[:thread_id]
    end
    
    test "mock graph can stream results" do
      graph = mock_graph(
        {
          stream_node: ->(state, _context) {
            state.merge(response: "Stream response")
          }
        },
        {
          stream_node: :END
        },
        :stream_node
      )
      
      steps = []
      graph.stream("test input") do |step|
        steps << step
      end
      
      assert_not_empty steps
      assert_equal "Stream response", steps.last[:state][:response]
      assert steps.last[:completed]
    end
  end
end
