require "langgraphrb_rails/version"
require "langgraphrb_rails/configuration"
require "langgraphrb_rails/helper"
require "langgraphrb_rails/engine"
require "langgraphrb_rails/railtie" if defined?(Rails)
require "langgraph_rb"

module LanggraphrbRails
  class << self
    attr_writer :configuration
    
    # Get the current configuration
    def configuration
      @configuration ||= Configuration.new
    end
    
    # Configure the gem
    def configure
      yield(configuration)
    end
    
    # Configure from a hash (e.g., from YAML)
    def configure_from_hash(config_hash)
      return unless config_hash.is_a?(Hash)
      
      if config_hash['store'].is_a?(Hash)
        configuration.store_adapter = config_hash['store']['adapter'] if config_hash['store']['adapter']
        configuration.store_options = config_hash['store']['options'] if config_hash['store']['options']
      end
      
      if config_hash['job'].is_a?(Hash)
        configuration.job_queue = config_hash['job']['queue'] if config_hash['job']['queue']
        configuration.max_retries = config_hash['job']['max_retries'] if config_hash['job']['max_retries']
      end
      
      if config_hash['error'].is_a?(Hash)
        configuration.on_error = config_hash['error']['policy'] if config_hash['error']['policy']
        configuration.max_retries = config_hash['error']['max_retries'] if config_hash['error']['max_retries']
      end
    end
    
    # Start a new graph run
    def start!(graph:, context: {}, state: {})
      # Generate a unique thread ID
      thread_id = SecureRandom.uuid
      
      # Create the run record if we have persistence
      if defined?(LanggraphRun)
        graph_name = graph.is_a?(String) ? graph : graph.name
        run = LanggraphRun.create!(
          thread_id: thread_id,
          graph: graph_name,
          context: context,
          state: state,
          status: :queued
        )
        
        return run
      else
        # If no persistence is available, delegate to LangGraphRB
        store = create_store
        LangGraphRB::Runner.start!(graph: graph, context: context, state: state, store: store)
        return { thread_id: thread_id }
      end
    end
    
    # Resume a graph run
    def resume!(run_id)
      # Find the run record
      run = LanggraphRun.find(run_id)
      
      # Create a store with the run's thread_id
      store = create_store
      
      # Get the graph class
      graph_class = run.graph.constantize
      
      # Resume execution
      result = LangGraphRB::Runner.resume!(
        thread_id: run.thread_id,
        store: store
      )
      
      # Update the run record
      run.update(
        state: result[:state],
        current_node: result[:current_node],
        status: result[:terminal] ? :succeeded : :running
      )
      
      result
    end
    
    # Create a store for LangGraphRB state persistence
    def create_store(adapter = nil, options = {})
      adapter ||= configuration.store_adapter
      options ||= configuration.store_options
      
      case adapter.to_sym
      when :redis
        require_relative "langgraphrb_rails/stores/redis"
        LanggraphrbRails::Stores::RedisStore.new(options)
      when :active_record
        require_relative "langgraphrb_rails/stores/active_record"
        LanggraphrbRails::Stores::ActiveRecordStore.new(options)
      else
        LangGraphRB::Stores::InMemoryStore.new
      end
    end
  end
end
