require "test_helper"
require "generators/langgraph_rb/graph_generator"

module LanggraphRb
  module Generators
    class GraphGeneratorTest < Rails::Generators::TestCase
      tests GraphGenerator
      destination Rails.root.join("tmp/generators")
      setup :prepare_destination

      test "generator creates graph file" do
        run_generator ["chat"]
        assert_file "app/graphs/chat_graph.rb"
        assert_file "app/graphs/chat_graph.rb", /class ChatGraph/
      end

      test "generator creates graph file with proper class name" do
        run_generator ["ai_assistant"]
        assert_file "app/graphs/ai_assistant_graph.rb"
        assert_file "app/graphs/ai_assistant_graph.rb", /class AiAssistantGraph/
      end
    end
  end
end
