require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class JobsGenerator < Rails::Generators::NamedBase
      include LanggraphrbRails::Generators::Compatibility
      source_root File.expand_path('templates', __dir__)
      
      desc "Creates background jobs for LanggraphRB graph processing"
      
      def create_run_job_file
        template "run_job.rb", "app/jobs/langgraph/run_job.rb"
      end
      
      def create_jobs_directory
        empty_directory "app/jobs/langgraph"
      end
      
      def add_job_configuration
        initializer_path = "config/initializers/langgraphrb_rails.rb"
        
        if File.exist?(Rails.root.join(initializer_path))
          inject_into_file initializer_path, after: "LanggraphrbRails.configure do |config|\n" do
            <<-RUBY
  # Configure job queue for LanggraphRB jobs
  config.job_queue = :langgraphrb
            RUBY
          end
        end
      end
    end
  end
end
