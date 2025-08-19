require "test_helper"
require "generators/langgraph_rb/job_generator"

module LanggraphRb
  module Generators
    class JobGeneratorTest < Rails::Generators::TestCase
      tests JobGenerator
      destination Rails.root.join("tmp/generators")
      setup :prepare_destination

      test "generator creates job file" do
        run_generator ["chat_processor"]
        assert_file "app/jobs/chat_processor_job.rb"
        assert_file "app/jobs/chat_processor_job.rb", /class ChatProcessorJob < ApplicationJob/
      end

      test "generator creates job with proper class name" do
        run_generator ["ai_assistant"]
        assert_file "app/jobs/ai_assistant_job.rb"
        assert_file "app/jobs/ai_assistant_job.rb", /class AiAssistantJob < ApplicationJob/
      end
    end
  end
end
