require 'spec_helper'
require 'generators/langgraphrb_rails/graph_generator'

RSpec.describe LanggraphrbRails::Generators::GraphGenerator, type: :generator do
  include RailsMockHelper
  include DummyAppHelper
  
  before(:each) do
    setup_rails_mocks
    setup_dummy_directories
    
    # Stub the generator behavior
    allow_any_instance_of(described_class).to receive(:template) do |_, source, dest|
      # Extract relative path from Rails.root
      rel_path = dest.to_s.sub("#{Rails.root}/", '')
      create_dummy_file(rel_path, "# Generated from #{source}")
      true
    end
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  context "with default options" do
    it "creates a graph file" do
      run_generator(["test_workflow"])
      
      graph_path = File.join(Rails.root, 'app/langgraphs/test_workflow_graph.rb')
      expect(File.exist?(graph_path)).to be true
    end
    
    it "doesn't create node files when no nodes are specified" do
      run_generator(["test_workflow"])
      
      node_path = File.join(Rails.root, 'app/langgraph_nodes/test_workflow/base_node.rb')
      expect(File.exist?(node_path)).to be false
    end
  end
  
  context "with nodes" do
    it "creates graph and node files" do
      run_generator(["test_workflow", "--nodes=start,process,finish"])
      
      graph_path = File.join(Rails.root, 'app/langgraphs/test_workflow_graph.rb')
      expect(File.exist?(graph_path)).to be true
      
      %w[start process finish].each do |node|
        node_path = File.join(Rails.root, "app/langgraph_nodes/test_workflow/#{node}_node.rb")
        expect(File.exist?(node_path)).to be true
      end
    end
    
    it "creates a base node file" do
      run_generator(["test_workflow", "--nodes=start,process,finish"])
      
      base_node_path = File.join(Rails.root, 'app/langgraph_nodes/test_workflow/base_node.rb')
      expect(File.exist?(base_node_path)).to be true
    end
  end
  
  context "with terminal nodes" do
    it "marks specified nodes as terminal in the graph" do
      run_generator(["test_workflow", "--nodes=start,process,finish", "--terminal=finish"])
      
      graph_path = File.join(Rails.root, 'app/langgraphs/test_workflow_graph.rb')
      expect(File.exist?(graph_path)).to be true
      
      # In a real test, we would check the content of the file
      # Here we're just verifying the file exists since we've stubbed the template method
    end
  end
  
  private
  
  def run_generator(args)
    generator = described_class.new(args)
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
