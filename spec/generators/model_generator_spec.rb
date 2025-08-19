# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/model_generator'

RSpec.describe LanggraphrbRails::Generators::ModelGenerator, type: :generator do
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
    
    # Mock ActiveRecord::Generators::Base
    module ActiveRecord
      module Generators
        class Base
          def self.next_migration_number(dirname)
            "20250812000001"
          end
        end
      end
      
      class Migration
        def self.current_version
          "7.1"
        end
      end
    end
  end
  
  describe "generator with attributes" do
    before { run_generator ["document", "title:string", "content:text", "user_id:integer", "metadata:jsonb"] }
    
    it "creates the model file" do
      assert_file "app/models/document.rb" do |content|
        assert_match(/class Document < ApplicationRecord/, content)
      end
    end
    
    it "creates the migration file" do
      assert_file "db/migrate/20250812000001_create_documents.rb" do |content|
        assert_match(/class CreateDocuments < ActiveRecord::Migration\[7.1\]/, content)
        assert_match(/create_table :documents do \|t\|/, content)
        assert_match(/t.string :title/, content)
        assert_match(/t.text :content/, content)
        assert_match(/t.integer :user_id/, content)
        assert_match(/t.jsonb :metadata/, content)
        assert_match(/t.timestamps/, content)
      end
    end
  end
  
  describe "generator with special attributes" do
    before { run_generator ["thread", "thread_id:string:uniq", "state:jsonb", "references:user:index"] }
    
    it "creates the model file with validations" do
      assert_file "app/models/thread.rb" do |content|
        assert_match(/class Thread < ApplicationRecord/, content)
        assert_match(/validates :thread_id, presence: true, uniqueness: true/, content)
        assert_match(/def state/, content)
        assert_match(/super \|\| \{\}/, content)
      end
    end
    
    it "creates the migration file with indexes" do
      assert_file "db/migrate/20250812000001_create_threads.rb" do |content|
        assert_match(/t.string :thread_id/, content)
        assert_match(/t.jsonb :state, default: \{\}/, content)
        assert_match(/t.references :user/, content)
        assert_match(/add_index :threads, :thread_id/, content)
      end
    end
  end
end
