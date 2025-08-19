# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/graph_generator'

RSpec.describe LanggraphrbRails::Generators::GraphGenerator, type: :generator do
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
    
    # Create app/langgraphs directory
    FileUtils.mkdir_p(File.join(destination_root, 'app', 'langgraphs'))
    FileUtils.mkdir_p(File.join(destination_root, 'app', 'langgraphs', 'nodes'))
  end
  
  describe "generator with nodes" do
    before { run_generator ["proposal", "parse_rfp", "generate_proposal", "review"] }
    
    it "creates the graph file" do
      assert_file "app/langgraphs/proposal_graph.rb" do |content|
        assert_match(/class ProposalGraph/, content)
        assert_match(/include LangGraphRB::Graph/, content)
        assert_match(/node :parse_rfp, to: :generate_proposal/, content)
        assert_match(/node :generate_proposal, to: :review/, content)
        assert_match(/node :review, terminal: true/, content)
      end
    end
    
    it "creates node files" do
      assert_file "app/langgraphs/nodes/parse_rfp.rb" do |content|
        assert_match(/class Nodes::ParseRfp < LangGraphRB::Node/, content)
        assert_match(/def call\(context:, state:\)/, content)
      end
      
      assert_file "app/langgraphs/nodes/generate_proposal.rb" do |content|
        assert_match(/class Nodes::GenerateProposal < LangGraphRB::Node/, content)
      end
      
      assert_file "app/langgraphs/nodes/review.rb" do |content|
        assert_match(/class Nodes::Review < LangGraphRB::Node/, content)
      end
    end
  end
  
  describe "generator without nodes" do
    before { run_generator ["simple"] }
    
    it "creates the graph file without nodes" do
      assert_file "app/langgraphs/simple_graph.rb" do |content|
        assert_match(/class SimpleGraph/, content)
        assert_match(/include LangGraphRB::Graph/, content)
        assert_no_match(/node :/, content)
      end
    end
    
    it "doesn't create node files" do
      assert_no_file "app/langgraphs/nodes/start.rb"
    end
  end
end
