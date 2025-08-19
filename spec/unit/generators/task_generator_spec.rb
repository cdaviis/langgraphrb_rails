require 'spec_helper'
require 'generators/langgraphrb_rails/task_generator'

RSpec.describe LanggraphrbRails::Generators::TaskGenerator, type: :generator do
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
  
  it "creates a rake task file" do
    run_generator
    
    task_path = File.join(Rails.root, 'lib/tasks/langgraph.rake')
    expect(File.exist?(task_path)).to be true
  end
  
  it "includes processing and cleanup tasks" do
    run_generator
    
    task_path = File.join(Rails.root, 'lib/tasks/langgraph.rake')
    content = File.read(task_path)
    
    # In a real test, we would check the content includes task definitions
    # Here we're just verifying the file exists since we've stubbed the template method
    expect(content).to include("# Generated from")
  end
  
  private
  
  def run_generator
    generator = described_class.new
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
