require "test_helper"
require "generators/langgraph_rb/install_generator"

module LanggraphRb
  module Generators
    class InstallGeneratorTest < Rails::Generators::TestCase
      tests InstallGenerator
      destination Rails.root.join("tmp/generators")
      setup :prepare_destination

      test "generator creates initializer file" do
        run_generator
        assert_file "config/initializers/langgraph_rb.rb"
      end

      test "generator creates config file" do
        run_generator
        assert_file "config/langgraph_rb.yml"
      end

      test "generator creates example graph" do
        run_generator
        assert_file "app/graphs/example_graph.rb"
      end
    end
  end
end
