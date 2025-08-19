require 'rails/generators/base'
require 'rails/generators/active_record'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class PersistenceGenerator < Rails::Generators::Base
      include Rails::Generators::Migration
      include LanggraphrbRails::Generators::Compatibility
      
      source_root File.expand_path('templates', __dir__)
      
      desc "Creates a LanggraphRun model and migration for persistence"
      
      def create_model_file
        template "langgraph_run.rb", "app/models/langgraph_run.rb"
      end
      
      def create_migration_file
        migration_template "create_langgraph_runs.rb", "db/migrate/create_langgraph_runs.rb"
      end
      
      def self.next_migration_number(dirname)
        ActiveRecord::Generators::Base.next_migration_number(dirname)
      end
    end
  end
end
