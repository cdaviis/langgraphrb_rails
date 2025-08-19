require 'rails_helper'

RSpec.describe LanggraphrbRails do
  describe '.version_info' do
    it 'returns version information' do
      info = described_class.version_info
      
      expect(info[:version]).to eq(LanggraphrbRails::VERSION)
      expect(info[:langgraph_rb_min_version]).to eq(LanggraphrbRails::LANGGRAPH_RB_MIN_VERSION)
      expect(info[:rails_min_version]).to eq(LanggraphrbRails::RAILS_MIN_VERSION)
    end
  end
  
  describe '.configuration' do
    it 'returns a configuration instance' do
      expect(described_class.configuration).to be_a(LanggraphrbRails::Configuration)
    end
    
    it 'allows setting a custom configuration' do
      original_config = described_class.configuration
      
      custom_config = LanggraphrbRails::Configuration.new
      custom_config.store_adapter = 'redis'
      
      described_class.configuration = custom_config
      expect(described_class.configuration.store_adapter).to eq('redis')
      
      # Restore original config
      described_class.configuration = original_config
    end
  end
  
  describe '.configure' do
    it 'yields the configuration for modification' do
      original_config = described_class.configuration
      
      described_class.configure do |config|
        config.store_adapter = 'memory'
        config.store_options = { ttl: 3600 }
      end
      
      expect(described_class.configuration.store_adapter).to eq('memory')
      expect(described_class.configuration.store_options).to eq({ ttl: 3600 })
      
      # Restore original config
      described_class.configuration = original_config
    end
  end
  
  describe '.configure_store' do
    it 'configures store settings' do
      original_config = described_class.configuration
      
      described_class.configure_store do |config|
        config.adapter = 'memory'
        config.options = { ttl: 7200 }
      end
      
      expect(described_class.configuration.store_adapter).to eq('memory')
      expect(described_class.configuration.store_options).to eq({ ttl: 7200 })
      
      # Restore original config
      described_class.configuration = original_config
    end
  end
  
  describe '.create_store' do
    it 'creates a store based on configuration' do
      original_config = described_class.configuration
      
      # Test with memory store
      described_class.configure_store do |config|
        config.adapter = 'memory'
      end
      
      store = described_class.create_store
      expect(store).to be_a(LangGraphRB::State::MemoryStore)
      
      # Restore original config
      described_class.configuration = original_config
    end
  end
end
