# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/persistence_generator'

RSpec.describe LanggraphrbRails::Generators::PersistenceGenerator, type: :generator do
  destination File.expand_path("../../tmp", __dir__)
  
  before do
    prepare_destination
    
    # Mock Rails constant
    unless defined?(Rails)
      class Rails
        def self.root
          Pathname.new(destination_root)
        end
        
        def self.env
          'test'
        end
      end
    end
    
    # Mock ActiveRecord::Migration
    unless defined?(ActiveRecord::Migration)
      module ActiveRecord
        class Migration
          def self.current_version
            '7.1'
          end
        end
      end
    end
  end
  
  describe "generator" do
    it "creates the model file" do
      run_generator
      
      assert_file "app/models/langgraph_run.rb" do |content|
        assert_match(/class LanggraphRun < ApplicationRecord/, content)
        assert_match(/enum status: \{/, content)
        assert_match(/scope :recent/, content)
        assert_match(/scope :expired/, content)
      end
    end
    
    it "creates the migration file" do
      run_generator
      
      assert_migration "db/migrate/create_langgraph_runs.rb" do |content|
        assert_match(/create_table :langgraph_runs/, content)
        assert_match(/t.string :thread_id/, content)
        assert_match(/t.string :graph/, content)
        assert_match(/t.jsonb :state/, content)
        assert_match(/t.jsonb :context/, content)
        assert_match(/add_index :langgraph_runs, :status/, content)
      end
    end
  end
end
