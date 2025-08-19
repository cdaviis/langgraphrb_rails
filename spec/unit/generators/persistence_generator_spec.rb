require 'spec_helper'
require 'generators/langgraphrb_rails/persistence_generator'

RSpec.describe LanggraphrbRails::Generators::PersistenceGenerator, type: :generator do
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
    
    allow_any_instance_of(described_class).to receive(:migration_template) do |_, source, dest|
      timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
      filename = "#{timestamp}_create_langgraph_runs.rb"
      rel_path = File.join('db/migrate', filename)
      create_dummy_file(rel_path, "# Generated migration from #{source}")
      true
    end
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  it "creates a model file" do
    run_generator
    
    model_path = File.join(Rails.root, 'app/models/langgraph_run.rb')
    expect(File.exist?(model_path)).to be true
  end
  
  it "creates a migration file" do
    run_generator
    
    # Check if any migration file was created
    migration_files = Dir.glob(File.join(Rails.root, 'db/migrate', '*_create_langgraph_runs.rb'))
    expect(migration_files).not_to be_empty
  end
  
  private
  
  def run_generator
    generator = described_class.new
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
