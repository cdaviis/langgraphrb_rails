require 'rails/generators/active_record'
require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class ModelGenerator < Rails::Generators::NamedBase
      include Rails::Generators::Migration
      include LanggraphrbRails::Generators::Compatibility
      
      source_root File.expand_path('templates', __dir__)
      
      argument :attributes, type: :array, default: [], banner: "field:type field:type"
      
      desc "Creates a model for LanggraphRB state persistence"
      
      def create_model_file
        template "model.rb", "app/models/#{file_name}.rb"
      end
      
      def create_migration_file
        migration_template "migration.rb", "db/migrate/create_#{table_name}.rb"
      end
      
      def self.next_migration_number(dirname)
        ActiveRecord::Generators::Base.next_migration_number(dirname)
      end
    end
  end
end
