require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class TaskGenerator < Rails::Generators::NamedBase
      include LanggraphrbRails::Generators::Compatibility
      source_root File.expand_path('templates', __dir__)
      
      desc "Creates rake tasks for LanggraphRB graph processing"
      
      def create_task_file
        template "task.rake", "lib/tasks/langgraph_#{file_name}.rake"
      end
    end
  end
end
