require 'spec_helper'
require_relative '../../../lib/langgraphrb_rails/stores/redis'

RSpec.describe LanggraphrbRails::Stores::RedisStore do
  let(:mock_redis) { instance_double('Redis') }
  let(:store) { described_class.new(client: mock_redis) }
  
  describe '#get' do
    context 'when key does not exist' do
      it 'returns nil' do
        expect(mock_redis).to receive(:get).with('langgraph_rb:thread123').and_return(nil)
        
        result = store.get('thread123')
        expect(result).to be_nil
      end
    end
    
    context 'when key exists' do
      it 'returns parsed JSON' do
        expect(mock_redis).to receive(:get).with('langgraph_rb:thread123').and_return('{"foo":"bar"}')
        
        result = store.get('thread123')
        expect(result).to eq({ 'foo' => 'bar' })
      end
    end
  end
  
  describe '#put' do
    it 'stores serialized JSON' do
      data = { 'foo' => 'bar' }
      thread_id = 'thread123'
      
      expect(mock_redis).to receive(:set).with("langgraph_rb:#{thread_id}", '{"foo":"bar"}')
      expect(mock_redis).to receive(:expire).with("langgraph_rb:#{thread_id}", 86400)
      
      store.put(thread_id, data)
    end
    
    describe 'with ttl' do
      it 'sets expiration' do
        data = { 'foo' => 'bar' }
        thread_id = 'thread123'
        ttl = 3600 # 1 hour
        
        expect(mock_redis).to receive(:set).with("langgraph_rb:#{thread_id}", '{"foo":"bar"}', ex: ttl)
        
        store.put(thread_id, data, ttl)
      end
    end
  end
  
  describe '#delete' do
    it 'removes key' do
      expect(mock_redis).to receive(:del).with('langgraph_rb:thread123').and_return(1)
      
      store.delete('thread123')
    end
  end
  
  describe '#exists?' do
    it 'checks if key exists' do
      expect(mock_redis).to receive(:exists?).with('langgraph_rb:thread123').and_return(true)
      
      result = store.exists?('thread123')
      expect(result).to be true
    end
  end
  
  describe '#namespace' do
    it 'returns the default namespace' do
      expect(store.namespace).to eq('langgraph_rb')
    end
    
    it 'allows setting a custom namespace' do
      custom_store = described_class.new(client: mock_redis, namespace: 'custom')
      expect(custom_store.namespace).to eq('custom')
    end
  end
  
  describe '.create' do
    it 'creates a new store with Redis client' do
      redis_double = double('Redis')
      expect(Redis).to receive(:new).with(url: 'redis://localhost:6379/0').and_return(redis_double)
      
      store = described_class.create(url: 'redis://localhost:6379/0')
      expect(store).to be_a(described_class)
    end
  end
end
