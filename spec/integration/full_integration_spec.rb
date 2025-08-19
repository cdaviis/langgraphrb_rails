# frozen_string_literal: true

require 'spec_helper'
require 'langgraphrb_rails'
require 'active_record'
require 'redis'

RSpec.describe "LanggraphrbRails Integration" do
  before(:all) do
    # Mock Rails constant
    unless defined?(Rails)
      class Rails
        def self.root
          Pathname.new(Dir.pwd)
        end
        
        def self.env
          'test'
        end
        
        def self.logger
          Logger.new(nil)
        end
      end
    end
    
    # Mock LanggraphRun model
    class LanggraphRun
      attr_accessor :id, :thread_id, :graph, :current_node, :state, :context, :status, :error
      
      def self.create!(attributes)
        new(attributes)
      end
      
      def self.find(id)
        @@records ||= {}
        @@records[id]
      end
      
      def initialize(attributes = {})
        @id = attributes[:id] || SecureRandom.uuid
        @thread_id = attributes[:thread_id]
        @graph = attributes[:graph]
        @current_node = attributes[:current_node]
        @state = attributes[:state] || {}
        @context = attributes[:context] || {}
        @status = attributes[:status] || :queued
        @error = attributes[:error]
        
        @@records ||= {}
        @@records[@id] = self
      end
      
      def update(attributes)
        attributes.each do |key, value|
          send("#{key}=", value) if respond_to?("#{key}=")
        end
        true
      end
      
      def running!
        @status = :running
      end
      
      def succeeded!(state = nil)
        @status = :succeeded
        @state = state if state
      end
      
      def failed!(error = nil)
        @status = :failed
        @error = error
      end
    end
    
    # Simple test graph
    class TestGraph
      include LangGraphRB::Graph
      
      node :start_node, to: :middle_node
      node :middle_node, to: :end_node
      node :end_node, terminal: true
    end
    
    # Simple test nodes
    module Nodes
      class StartNode < LangGraphRB::Node
        def call(context:, state:)
          ok state: state.merge("start" => "started")
        end
      end
      
      class MiddleNode < LangGraphRB::Node
        def call(context:, state:)
          ok state: state.merge("middle" => "processed")
        end
      end
      
      class EndNode < LangGraphRB::Node
        def call(context:, state:)
          ok state: state.merge("end" => "finished"), terminal: true
        end
      end
    end
  end
  
  describe "Configuration" do
    it "loads configuration from hash" do
      config_hash = {
        'store' => {
          'adapter' => 'memory',
          'options' => { 'ttl' => 3600 }
        },
        'job' => {
          'queue' => 'test_queue',
          'max_retries' => 5
        },
        'error' => {
          'policy' => 'retry',
          'max_retries' => 3
        }
      }
      
      LanggraphrbRails.configure_from_hash(config_hash)
      
      expect(LanggraphrbRails.configuration.store_adapter).to eq('memory')
      expect(LanggraphrbRails.configuration.job_queue).to eq('test_queue')
      expect(LanggraphrbRails.configuration.max_retries).to eq(3)
    end
    
    it "configures via block" do
      LanggraphrbRails.configure do |config|
        config.store_adapter = :redis
        config.store_options = { url: "redis://localhost:6379/1" }
      end
      
      expect(LanggraphrbRails.configuration.store_adapter).to eq(:redis)
      expect(LanggraphrbRails.configuration.store_options).to eq({ url: "redis://localhost:6379/1" })
    end
  end
  
  describe "Store creation" do
    it "creates a Redis store" do
      LanggraphrbRails.configure do |config|
        config.store_adapter = :redis
        config.store_options = { url: "redis://localhost:6379/1" }
      end
      
      store = LanggraphrbRails.create_store
      expect(store).to be_a(LanggraphrbRails::Stores::RedisStore)
    end
    
    it "creates an ActiveRecord store" do
      LanggraphrbRails.configure do |config|
        config.store_adapter = :active_record
        config.store_options = { model: "LanggraphRun" }
      end
      
      store = LanggraphrbRails.create_store
      expect(store).to be_a(LanggraphrbRails::Stores::ActiveRecordStore)
    end
    
    it "falls back to InMemoryStore" do
      LanggraphrbRails.configure do |config|
        config.store_adapter = :unknown
      end
      
      store = LanggraphrbRails.create_store
      expect(store).to be_a(LangGraphRB::Stores::InMemoryStore)
    end
  end
  
  describe "Graph execution" do
    before do
      LanggraphrbRails.configure do |config|
        config.store_adapter = :memory
      end
    end
    
    it "starts a graph run" do
      run = LanggraphrbRails.start!(
        graph: "TestGraph",
        context: { user_id: 1 },
        state: { initial: true }
      )
      
      expect(run).to be_a(LanggraphRun)
      expect(run.thread_id).to be_present
      expect(run.graph).to eq("TestGraph")
      expect(run.status).to eq(:queued)
    end
    
    it "resumes a graph run" do
      # Start a run
      run = LanggraphrbRails.start!(
        graph: "TestGraph",
        context: { user_id: 1 },
        state: { initial: true }
      )
      
      # Mock the LangGraphRB::Runner.resume! method
      allow(LangGraphRB::Runner).to receive(:resume!).and_return({
        state: { "start" => "started", "middle" => "processed", "end" => "finished" },
        current_node: "end_node",
        terminal: true
      })
      
      # Resume the run
      result = LanggraphrbRails.resume!(run.id)
      
      # Verify the result
      expect(result[:state]).to include("start" => "started")
      expect(result[:state]).to include("middle" => "processed")
      expect(result[:state]).to include("end" => "finished")
      expect(result[:terminal]).to be true
      
      # Verify the run was updated
      run = LanggraphRun.find(run.id)
      expect(run.status).to eq(:succeeded)
    end
  end
end
