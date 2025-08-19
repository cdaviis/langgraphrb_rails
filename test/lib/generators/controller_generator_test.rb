require "test_helper"
require "generators/langgraph_rb/controller_generator"

module LanggraphRb
  module Generators
    class ControllerGeneratorTest < Rails::Generators::TestCase
      tests ControllerGenerator
      destination Rails.root.join("tmp/generators")
      setup :prepare_destination

      test "generator creates controller file" do
        run_generator ["chat"]
        assert_file "app/controllers/chat_controller.rb"
        assert_file "app/controllers/chat_controller.rb", /class ChatController < ApplicationController/
      end

      test "generator creates view files for specified actions" do
        run_generator ["chat", "index", "show"]
        assert_file "app/views/chat/index.html.erb"
        assert_file "app/views/chat/show.html.erb"
      end

      test "generator adds routes" do
        run_generator ["chat"]
        assert_file "config/routes.rb", /resources :chat/
      end
    end
  end
end
