require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphRb
  module Generators
    class ModelGenerator < Rails::Generators::NamedBase
      include LanggraphRb::Generators::Compatibility
      include Rails::Generators::Migration
      source_root File.expand_path('model/templates', __dir__)
      
      desc "Creates a new model for LangGraphRB state persistence"
      
      argument :attributes, type: :array, default: [], banner: "field:type field:type"
      
      def create_model_file
        template "model.rb", File.join("app/models", "#{file_name}.rb")
      end
      
      def create_migration
        migration_template "migration.rb", "db/migrate/create_#{table_name}.rb"
      end
      
      private
      
      def migration_class_name
        "Create#{class_name.pluralize}"
      end
      
      def self.next_migration_number(dirname)
        ActiveRecord::Generators::Base.next_migration_number(dirname)
      end
    end
  end
end
