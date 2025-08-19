require 'spec_helper'
require 'generators/langgraphrb_rails/jobs_generator'

RSpec.describe LanggraphrbRails::Generators::JobsGenerator, type: :generator do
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
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  it "creates a job directory" do
    run_generator
    
    job_dir = File.join(Rails.root, 'app/jobs/langgraph')
    expect(File.directory?(job_dir)).to be true
  end
  
  it "creates a run job file" do
    run_generator
    
    job_path = File.join(Rails.root, 'app/jobs/langgraph/run_job.rb')
    expect(File.exist?(job_path)).to be true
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
  
  private
  
  def run_generator
    generator = described_class.new
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
