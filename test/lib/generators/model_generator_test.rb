require "test_helper"
require "generators/langgraph_rb/model_generator"

module LanggraphRb
  module Generators
    class ModelGeneratorTest < Rails::Generators::TestCase
      tests ModelGenerator
      destination Rails.root.join("tmp/generators")
      setup :prepare_destination

      test "generator creates model file" do
        run_generator ["graph_state"]
        assert_file "app/models/graph_state.rb"
        assert_file "app/models/graph_state.rb", /class GraphState < ApplicationRecord/
      end

      test "generator creates migration file" do
        run_generator ["graph_state"]
        assert_migration "db/migrate/create_graph_states.rb"
        assert_migration "db/migrate/create_graph_states.rb", /create_table :graph_states/
      end

      test "generator handles additional attributes" do
        run_generator ["graph_state", "user_id:integer", "expires_at:datetime"]
        assert_migration "db/migrate/create_graph_states.rb", /t\.integer :user_id/
        assert_migration "db/migrate/create_graph_states.rb", /t\.datetime :expires_at/
      end
    end
  end
end
