require 'spec_helper'
require 'langgraphrb_rails/railtie'

RSpec.describe LanggraphrbRails::Railtie do
  include RailsMockHelper
  include DummyAppHelper
  
  before(:each) do
    setup_rails_mocks
    setup_dummy_directories
    
    # Create a sample config file
    config_content = <<~YAML
      default: &default
        persistence:
          adapter: active_record
      
      test:
        <<: *default
    YAML
    
    create_dummy_file('config/langgraphrb_rails.yml', config_content)
    
    # Mock Rails initialization
    @initializers = []
    config = double('config')
    allow(config).to receive(:to_prepare).and_yield
    allow(config).to receive(:after_initialize).and_yield
    allow(config).to receive(:eager_load_paths).and_return([])
    allow(config).to receive(:autoload_paths).and_return([])
    
    # Mock initializers
    allow(described_class).to receive(:initializers).and_return(@initializers)
    allow(described_class).to receive(:config).and_return(config)
    
    # Mock Rails application
    app = double('app')
    allow(app).to receive(:config).and_return(config)
    allow(Rails).to receive(:application).and_return(app)
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  describe "initialization" do
    it "adds autoload paths" do
      # Setup expectations
      expect_any_instance_of(described_class).to receive(:add_autoload_paths)
      
      # Trigger initialization
      railtie = described_class.instance
      railtie.run_initializers(nil, {})
    end
    
    it "loads configuration" do
      # Setup expectations
      expect(LanggraphrbRails::Configuration).to receive(:load).and_call_original
      
      # Trigger initialization
      railtie = described_class.instance
      railtie.run_initializers(nil, {})
    end
  end
  
  describe "#add_autoload_paths" do
    it "adds langgraphs directory to autoload paths" do
      # Setup expectations
      paths = []
      config = double('config')
      allow(config).to receive(:eager_load_paths).and_return(paths)
      allow(config).to receive(:autoload_paths).and_return(paths)
      allow(Rails.application).to receive(:config).and_return(config)
      
      # Call method
      railtie = described_class.instance
      railtie.send(:add_autoload_paths)
      
      # Verify paths were added
      expect(paths).to include(Rails.root.join('app/langgraphs').to_s)
      expect(paths).to include(Rails.root.join('app/langgraph_nodes').to_s)
    end
  end
end
