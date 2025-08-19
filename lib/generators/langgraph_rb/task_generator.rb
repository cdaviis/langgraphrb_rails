require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphRb
  module Generators
    class TaskGenerator < Rails::Generators::NamedBase
      include LanggraphRb::Generators::Compatibility
      source_root File.expand_path('task/templates', __dir__)
      
      desc "Creates a new task for LangGraphRB background processing"
      
      def create_task_file
        template "task.rake", File.join("lib/tasks", "#{file_name}.rake")
      end
      
      private
      
      def task_name
        file_name.underscore
      end
    end
  end
end
