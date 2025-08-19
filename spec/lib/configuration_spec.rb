require 'rails_helper'
require 'langgraphrb_rails/configuration'

RSpec.describe LanggraphrbRails::Configuration do
  subject(:config) { described_class.new }

  describe 'default settings' do
    it 'uses memory as the default store adapter' do
      expect(config.store_adapter).to eq('memory')
    end

    it 'has empty store options by default' do
      expect(config.store_options).to eq({})
    end

    it 'has empty observers by default' do
      expect(config.observers).to eq([])
    end
  end

  describe '#store_adapter=' do
    it 'allows setting the store adapter' do
      config.store_adapter = 'redis'
      expect(config.store_adapter).to eq('redis')
    end
  end

  describe '#store_options=' do
    it 'allows setting store options' do
      options = { url: 'redis://localhost:6379/0', ttl: 3600 }
      config.store_options = options
      expect(config.store_options).to eq(options)
    end
  end

  describe '#observers=' do
    it 'allows setting observers' do
      observers = ['logger', 'tracer']
      config.observers = observers
      expect(config.observers).to eq(observers)
    end
  end

  describe '#create_store' do
    context 'with memory adapter' do
      it 'returns a memory store instance' do
        config.store_adapter = 'memory'
        expect(config.create_store).to be_a(LangGraphRB::State::MemoryStore)
      end
    end

    context 'with redis adapter' do
      it 'returns a redis store instance' do
        # Mock Redis client
        redis_client = double('Redis')
        allow(Redis).to receive(:new).and_return(redis_client)

        config.store_adapter = 'redis'
        config.store_options = { url: 'redis://localhost:6379/0' }
        
        expect(config.create_store).to be_a(LanggraphrbRails::Stores::RedisStore)
      end
    end

    context 'with active_record adapter' do
      it 'returns an active_record store instance' do
        mock_model = double('ActiveRecordModel')
        
        config.store_adapter = 'active_record'
        config.store_options = { model: mock_model }
        
        expect(config.create_store).to be_a(LanggraphrbRails::Stores::ActiveRecordStore)
      end
    end

    context 'with unknown adapter' do
      it 'raises an error' do
        config.store_adapter = 'unknown'
        expect { config.create_store }.to raise_error(ArgumentError)
      end
    end
  end
end
