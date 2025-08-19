require 'spec_helper'
require 'generators/langgraphrb_rails/tracing_generator'

RSpec.describe LanggraphrbRails::Generators::TracingGenerator, type: :generator do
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
    
    allow_any_instance_of(described_class).to receive(:inject_into_file) do |_, path, content, _|
      # For testing purposes, we'll just create the file if it doesn't exist
      rel_path = path.to_s.sub("#{Rails.root}/", '')
      full_path = File.join(Rails.root, rel_path)
      
      unless File.exist?(full_path)
        create_dummy_file(rel_path, "# Original initializer content")
      end
      
      # Append the content to simulate injection
      File.open(full_path, 'a') { |f| f.write("\n#{content}") }
      true
    end
    
    allow_any_instance_of(described_class).to receive(:append_to_file) do |_, path, content|
      # For testing purposes, we'll just create the file if it doesn't exist
      rel_path = path.to_s.sub("#{Rails.root}/", '')
      full_path = File.join(Rails.root, rel_path)
      
      unless File.exist?(full_path)
        create_dummy_file(rel_path, "# Original .env.sample content")
      end
      
      # Append the content
      File.open(full_path, 'a') { |f| f.write("\n#{content}") }
      true
    end
    
    # Mock gem availability check
    allow_any_instance_of(described_class).to receive(:gem_available?).with('langsmithrb').and_return(true)
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  it "creates a traced concern file" do
    run_generator
    
    concern_path = File.join(Rails.root, 'app/langgraph_nodes/concerns/traced.rb')
    expect(File.exist?(concern_path)).to be true
  end
  
  it "updates the initializer" do
    # Create initializer first
    initializer_path = 'config/initializers/langgraphrb_rails.rb'
    create_dummy_file(initializer_path, "# Original initializer content")
    
    run_generator
    
    full_path = File.join(Rails.root, initializer_path)
    content = File.read(full_path)
    
    # Check if the initializer was updated
    expect(content).to include("Original initializer content")
    expect(content).to include("# Generated from")
  end
  
  it "updates the .env.sample file" do
    # Create .env.sample first
    env_path = '.env.sample'
    create_dummy_file(env_path, "# Original .env.sample content")
    
    run_generator
    
    full_path = File.join(Rails.root, env_path)
    content = File.read(full_path)
    
    # Check if the .env.sample was updated
    expect(content).to include("Original .env.sample content")
    expect(content).to include("LANGSMITH_API_KEY=")
    expect(content).to include("LANGSMITH_PROJECT=")
  end
  
  context "when langsmithrb gem is not available" do
    before do
      allow_any_instance_of(described_class).to receive(:gem_available?).with('langsmithrb').and_return(false)
    end
    
    it "raises an error" do
      expect {
        run_generator
      }.to raise_error(RuntimeError, /The langsmithrb gem is required/)
    end
  end
  
  private
  
  def run_generator
    generator = described_class.new
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
