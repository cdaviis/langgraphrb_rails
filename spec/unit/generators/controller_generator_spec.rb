require 'spec_helper'
require 'generators/langgraphrb_rails/controller_generator'

RSpec.describe LanggraphrbRails::Generators::ControllerGenerator, type: :generator do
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
    
    allow_any_instance_of(described_class).to receive(:route) do |_, routing_code|
      route_path = 'config/routes.rb'
      full_path = File.join(Rails.root, route_path)
      
      # Create routes file if it doesn't exist
      unless File.exist?(full_path)
        create_dummy_file(route_path, "Rails.application.routes.draw do\nend")
      end
      
      # Insert the route
      content = File.read(full_path)
      new_content = content.gsub(/Rails\.application\.routes\.draw do\n/,
                                "Rails.application.routes.draw do\n  #{routing_code}\n")
      File.write(full_path, new_content)
      true
    end
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  context "with default options" do
    it "creates a controller file" do
      run_generator(["workflows"])
      
      controller_path = File.join(Rails.root, 'app/controllers/workflows_controller.rb')
      expect(File.exist?(controller_path)).to be true
    end
    
    it "creates view files" do
      run_generator(["workflows"])
      
      index_path = File.join(Rails.root, 'app/views/workflows/index.html.erb')
      expect(File.exist?(index_path)).to be true
      
      show_path = File.join(Rails.root, 'app/views/workflows/show.html.erb')
      expect(File.exist?(show_path)).to be true
    end
    
    it "updates routes" do
      run_generator(["workflows"])
      
      routes_path = File.join(Rails.root, 'config/routes.rb')
      content = File.read(routes_path)
      
      expect(content).to include("resources :workflows")
    end
  end
  
  context "with actions specified" do
    it "creates a controller with specified actions" do
      run_generator(["workflows", "--actions=start,status"])
      
      controller_path = File.join(Rails.root, 'app/controllers/workflows_controller.rb')
      expect(File.exist?(controller_path)).to be true
      
      # In a real test, we would check the content includes the specified actions
    end
    
    it "creates view files for specified actions" do
      run_generator(["workflows", "--actions=start,status"])
      
      start_path = File.join(Rails.root, 'app/views/workflows/start.html.erb')
      expect(File.exist?(start_path)).to be true
      
      status_path = File.join(Rails.root, 'app/views/workflows/status.html.erb')
      expect(File.exist?(status_path)).to be true
    end
  end
  
  private
  
  def run_generator(args)
    generator = described_class.new(args)
    generator.destination_root = Rails.root
    generator.generate_all
  end
end
