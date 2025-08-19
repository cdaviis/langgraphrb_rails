require "test_helper"
require "generators/langgraph_rb/task_generator"

module LanggraphRb
  module Generators
    class TaskGeneratorTest < Rails::Generators::TestCase
      tests TaskGenerator
      destination Rails.root.join("tmp/generators")
      setup :prepare_destination

      test "generator creates task file" do
        run_generator ["chat_processor"]
        assert_file "lib/tasks/chat_processor.rake"
        assert_file "lib/tasks/chat_processor.rake", /namespace :langgraph_rb do/
        assert_file "lib/tasks/chat_processor.rake", /namespace :chat_processor do/
      end

      test "generator creates task with proper namespace" do
        run_generator ["ai_assistant"]
        assert_file "lib/tasks/ai_assistant.rake"
        assert_file "lib/tasks/ai_assistant.rake", /namespace :ai_assistant do/
      end
    end
  end
end
