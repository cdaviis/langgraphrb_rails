require 'spec_helper'
require_relative '../../../lib/langgraphrb_rails/stores/active_record'

RSpec.describe LanggraphrbRails::Stores::ActiveRecordStore do
  # Create a mock model class for testing
  let(:mock_model_class) do
    klass = Class.new do
      class << self
        attr_accessor :records
        
        # Add a name method for the cache key in cleanup_expired
        def name
          'MockModel'
        end
        
        # Add underscore method for the cache key
        def underscore
          'mock_model'
        end
      end
      
      self.records = {}
      
      attr_accessor :thread_id, :state
      
      def initialize(attributes = {})
        @thread_id = attributes[:thread_id]
        @state = attributes[:state]
        self.class.records[thread_id] = self if thread_id
      end
      
      def save!
        self.class.records[@thread_id] = self
        true
      end
      
      def destroy
        self.class.records.delete(@thread_id)
        true
      end
      
      def self.find_by(conditions)
        records[conditions[:thread_id]]
      end
      
      def self.find_or_initialize_by(conditions)
        records[conditions[:thread_id]] || new(conditions)
      end
      
      def self.exists?(conditions)
        records.key?(conditions[:thread_id])
      end
      
      def self.find_each(&block)
        records.values.each(&block)
      end
      
      def self.reset!
        self.records = {}
      end
    end
    
    klass
  end
  
  let(:store) { described_class.new(model: mock_model_class) }
  
  before do
    mock_model_class.reset!
  end
  
  describe '#get' do
    context 'when record does not exist' do
      it 'returns nil' do
        result = store.get('thread123')
        expect(result).to be_nil
      end
    end
    
    context 'when record exists' do
      it 'returns state' do
        mock_model_class.new(thread_id: 'thread123', state: { 'foo' => 'bar' })
        
        result = store.get('thread123')
        expect(result).to eq({ 'foo' => 'bar' })
      end
    end
  end
  
  describe '#put' do
    context 'when record does not exist' do
      it 'creates new record' do
        data = { 'foo' => 'bar' }
        result = store.put('thread123', data)
        
        expect(result).to eq(data)
        
        record = mock_model_class.find_by(thread_id: 'thread123')
        expect(record).not_to be_nil
        expect(record.state).to eq(data)
      end
    end
    
    context 'when record exists' do
      it 'updates existing record' do
        mock_model_class.new(thread_id: 'thread123', state: { 'old' => 'data' })
        
        data = { 'new' => 'data' }
        result = store.put('thread123', data)
        
        expect(result).to eq(data)
        
        record = mock_model_class.find_by(thread_id: 'thread123')
        expect(record.state).to eq(data)
      end
    end
  end
  
  describe '#delete' do
    it 'removes record' do
      mock_model_class.new(thread_id: 'thread123', state: { 'foo' => 'bar' })
      
      store.delete('thread123')
      
      expect(mock_model_class.find_by(thread_id: 'thread123')).to be_nil
    end
  end
  
  describe '#exists?' do
    it 'checks if record exists' do
      expect(store.exists?('thread123')).to be false
      
      mock_model_class.new(thread_id: 'thread123', state: { 'foo' => 'bar' })
      
      expect(store.exists?('thread123')).to be true
    end
  end
  
  describe '#cleanup_expired' do
    context 'with ttl' do
      let(:store) { described_class.new(model: mock_model_class, ttl: 3600) }
      
      before do
        # Define Rails constant for testing
        unless defined?(Rails)
          module Rails; end
        end
      end
      
      it 'removes expired records' do
        # Mock Rails.cache
        cache_mock = double('cache')
        allow(Rails).to receive(:cache).and_return(cache_mock)
        
        # Create records
        mock_model_class.new(thread_id: 'active', state: { 'foo' => 'bar' })
        mock_model_class.new(thread_id: 'expired', state: { 'baz' => 'qux' })
        
        # Mock cache.exist? to return true for active and false for expired
        expect(cache_mock).to receive(:exist?).with('mockmodel:active:expiry').and_return(true)
        expect(cache_mock).to receive(:exist?).with('mockmodel:expired:expiry').and_return(false)
        
        # Run cleanup
        store.cleanup_expired
        
        # Verify active record still exists but expired one is gone
        expect(mock_model_class.exists?(thread_id: 'active')).to be true
        expect(mock_model_class.exists?(thread_id: 'expired')).to be false
      end
    end
  end
end
