# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/jobs_generator'

RSpec.describe LanggraphrbRails::Generators::JobsGenerator, type: :generator do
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
    
    # Create initializer file
    FileUtils.mkdir_p(File.join(destination_root, 'config', 'initializers'))
    File.write(
      File.join(destination_root, 'config', 'initializers', 'langgraphrb_rails.rb'),
      "LanggraphrbRails.configure do |config|\n  # Configuration\nend"
    )
  end
  
  describe "generator" do
    before { run_generator }
    
    it "creates the jobs directory" do
      assert_directory "app/jobs/langgraph"
    end
    
    it "creates the run job file" do
      assert_file "app/jobs/langgraph/run_job.rb" do |content|
        assert_match(/module Langgraph/, content)
        assert_match(/class RunJob < ApplicationJob/, content)
        assert_match(/queue_as \{ LanggraphrbRails.configuration.job_queue \|\| :default \}/, content)
        assert_match(/def perform\(run_id\)/, content)
        assert_match(/retry_on StandardError/, content)
      end
    end
    
    it "updates the initializer file" do
      assert_file "config/initializers/langgraphrb_rails.rb" do |content|
        assert_match(/Configure job queue for LanggraphRB jobs/, content)
        assert_match(/config.job_queue = :langgraphrb/, content)
      end
    end
  end
end
