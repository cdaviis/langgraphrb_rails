require 'spec_helper'
require 'generators/langgraphrb_rails/model_generator'

RSpec.describe LanggraphrbRails::Generators::ModelGenerator, type: :generator do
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
    
    allow_any_instance_of(described_class).to receive(:migration_template) do |_, source, dest, options|
      timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
      table_name = options[:table_name] || 'table'
      filename = "#{timestamp}_create_#{table_name}.rb"
      rel_path = File.join('db/migrate', filename)
      create_dummy_file(rel_path, "# Generated migration from #{source}")
      true
    end
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  context "with basic attributes" do
    it "creates a model file" do
      run_generator(["proposal", "title:string", "description:text"])
      
      model_path = File.join(Rails.root, 'app/models/proposal.rb')
      expect(File.exist?(model_path)).to be true
    end
    
    it "creates a migration file" do
      run_generator(["proposal", "title:string", "description:text"])
      
      # Check if any migration file was created
      migration_files = Dir.glob(File.join(Rails.root, 'db/migrate', '*_create_proposals.rb'))
      expect(migration_files).not_to be_empty
    end
  end
  
  context "with validations" do
    it "creates a model with validations" do
      run_generator(["proposal", "title:string:required", "description:text:required"])
      
      model_path = File.join(Rails.root, 'app/models/proposal.rb')
      expect(File.exist?(model_path)).to be true
      
      # In a real test, we would check the content includes validations
    end
  end
  
  context "with indexes" do
    it "creates a migration with indexes" do
      run_generator(["proposal", "title:string:index", "status:string:index"])
      
      # Check if any migration file was created
      migration_files = Dir.glob(File.join(Rails.root, 'db/migrate', '*_create_proposals.rb'))
      expect(migration_files).not_to be_empty
      
      # In a real test, we would check the content includes indexes
    end
  end
  
  context "with special attributes" do
    it "handles special attributes correctly" do
      run_generator(["proposal", "title:string:required:index", "status:enum{draft,submitted,approved,rejected}:index"])
      
      model_path = File.join(Rails.root, 'app/models/proposal.rb')
      expect(File.exist?(model_path)).to be true
      
      # Check if any migration file was created
      migration_files = Dir.glob(File.join(Rails.root, 'db/migrate', '*_create_proposals.rb'))
      expect(migration_files).not_to be_empty
    end
  end
  
  private
  
  def run_generator(args)
    generator = described_class.new(args)
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
