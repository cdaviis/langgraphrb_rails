require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphRb
  module Generators
    class JobGenerator < Rails::Generators::NamedBase
      include LanggraphRb::Generators::Compatibility
      source_root File.expand_path('job/templates', __dir__)
      
      desc "Creates a new job for LangGraphRB background processing"
      
      def create_job_file
        template "job.rb", File.join("app/jobs", "#{file_name}_job.rb")
      end
      
      private
      
      def job_class_name
        "#{class_name}Job"
      end
      
      def graph_class_name
        "#{class_name.gsub(/Job$/, '')}Graph"
      end
    end
  end
end
