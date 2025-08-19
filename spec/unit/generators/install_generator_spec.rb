require 'spec_helper'
require 'generators/langgraphrb_rails/install_generator'

RSpec.describe LanggraphrbRails::Generators::InstallGenerator, type: :generator do
  include RailsMockHelper
  include DummyAppHelper
  
  before(:each) do
    setup_rails_mocks
    setup_dummy_directories
    
    # Stub the generator behavior
    allow_any_instance_of(described_class).to receive(:create_file) do |_, dest, *args|
      # Extract relative path from Rails.root
      rel_path = dest.to_s.sub("#{Rails.root}/", '')
      create_dummy_file(rel_path, args.first || "# Generated content")
      true
    end
    
    allow_any_instance_of(described_class).to receive(:directory) do |_, source, dest|
      # Create the directory
      full_path = File.join(Rails.root, dest)
      FileUtils.mkdir_p(full_path) unless File.directory?(full_path)
      true
    end
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  it "creates initializer file" do
    run_generator
    
    initializer_path = File.join(Rails.root, 'config/initializers/langgraphrb_rails.rb')
    expect(File.exist?(initializer_path)).to be true
  end
  
  it "creates config file" do
    run_generator
    
    config_path = File.join(Rails.root, 'config/langgraphrb_rails.yml')
    expect(File.exist?(config_path)).to be true
  end
  
  it "creates example graph directory" do
    run_generator
    
    graph_dir = File.join(Rails.root, 'app/langgraphs')
    expect(File.directory?(graph_dir)).to be true
  end
  
  it "creates example node directory" do
    run_generator
    
    node_dir = File.join(Rails.root, 'app/langgraph_nodes')
    expect(File.directory?(node_dir)).to be true
  end
  
  private
  
  def run_generator
    generator = described_class.new
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
