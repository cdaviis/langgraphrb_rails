# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/task_generator'

RSpec.describe LanggraphrbRails::Generators::TaskGenerator, type: :generator do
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
    
    # Create lib/tasks directory
    FileUtils.mkdir_p(File.join(destination_root, 'lib', 'tasks'))
  end
  
  describe "generator" do
    before { run_generator ["proposal"] }
    
    it "creates the rake task file" do
      assert_file "lib/tasks/langgraph_proposal.rake" do |content|
        assert_match(/namespace :langgraph_proposal do/, content)
        assert_match(/desc "Process pending Proposal graph runs"/, content)
        assert_match(/task process: :environment do/, content)
        assert_match(/desc "Clean up expired Proposal graph runs"/, content)
        assert_match(/task cleanup: :environment do/, content)
        assert_match(/LanggraphRun.where\(graph: "ProposalGraph"/, content)
      end
    end
  end
end
