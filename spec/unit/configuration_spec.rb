require 'spec_helper'
require 'langgraphrb_rails/configuration'

RSpec.describe LanggraphrbRails::Configuration do
  include RailsMockHelper
  include DummyAppHelper
  
  before(:each) do
    setup_rails_mocks
    setup_dummy_directories
    
    # Create a sample config file
    @config_content = <<~YAML
      default: &default
        persistence:
          adapter: active_record
        jobs:
          queue: langgraph
          retry_limit: 3
        tracing:
          enabled: false
      
      development:
        <<: *default
        persistence:
          adapter: redis
          url: <%= ENV.fetch('REDIS_URL', 'redis://localhost:6379/1') %>
          expires_in: 86400
      
      test:
        <<: *default
        persistence:
          adapter: memory
      
      production:
        <<: *default
        persistence:
          adapter: active_record
        jobs:
          queue: langgraph_production
          retry_limit: 5
        tracing:
          enabled: true
          project: <%= ENV.fetch('LANGSMITH_PROJECT', 'default') %>
    YAML
    
    create_dummy_file('config/langgraphrb_rails.yml', @config_content)
  end
  
  after(:each) do
    cleanup_dummy_directories
  end
  
  describe ".load" do
    it "loads configuration from YAML file" do
      config = described_class.load(Rails.root.join('config/langgraphrb_rails.yml'))
      
      expect(config).to be_a(described_class)
      expect(config.persistence.adapter).to eq('memory') # Test environment
    end
    
    it "processes ERB in the YAML file" do
      # Set environment variable
      allow(ENV).to receive(:fetch).with('REDIS_URL', 'redis://localhost:6379/1').and_return('redis://custom:6379/1')
      
      # Mock Rails.env to be development
      allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new('development'))
      
      config = described_class.load(Rails.root.join('config/langgraphrb_rails.yml'))
      
      expect(config.persistence.url).to eq('redis://custom:6379/1')
    end
    
    it "raises error for missing file" do
      expect {
        described_class.load(Rails.root.join('config/nonexistent.yml'))
      }.to raise_error(Errno::ENOENT)
    end
  end
  
  describe "#persistence" do
    it "returns persistence configuration" do
      config = described_class.load(Rails.root.join('config/langgraphrb_rails.yml'))
      
      expect(config.persistence).to respond_to(:adapter)
      expect(config.persistence.adapter).to eq('memory') # Test environment
    end
  end
  
  describe "#jobs" do
    it "returns jobs configuration" do
      config = described_class.load(Rails.root.join('config/langgraphrb_rails.yml'))
      
      expect(config.jobs).to respond_to(:queue)
      expect(config.jobs).to respond_to(:retry_limit)
      expect(config.jobs.queue).to eq('langgraph')
      expect(config.jobs.retry_limit).to eq(3)
    end
  end
  
  describe "#tracing" do
    it "returns tracing configuration" do
      config = described_class.load(Rails.root.join('config/langgraphrb_rails.yml'))
      
      expect(config.tracing).to respond_to(:enabled)
      expect(config.tracing.enabled).to eq(false)
    end
    
    it "returns production tracing configuration" do
      # Mock Rails.env to be production
      allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new('production'))
      
      # Set environment variable
      allow(ENV).to receive(:fetch).with('LANGSMITH_PROJECT', 'default').and_return('my_project')
      
      config = described_class.load(Rails.root.join('config/langgraphrb_rails.yml'))
      
      expect(config.tracing.enabled).to eq(true)
      expect(config.tracing.project).to eq('my_project')
    end
  end
  
  describe "#method_missing" do
    it "allows accessing configuration values via method calls" do
      config = described_class.new({
        'custom_key' => 'custom_value',
        'nested' => { 'key' => 'value' }
      })
      
      expect(config.custom_key).to eq('custom_value')
      expect(config.nested.key).to eq('value')
    end
    
    it "returns nil for undefined keys" do
      config = described_class.new({})
      
      expect(config.undefined_key).to be_nil
    end
  end
end
