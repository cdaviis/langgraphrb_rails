module LanggraphrbRails
  class Configuration
    attr_accessor :store_adapter, :store_options
    attr_accessor :observers
    attr_accessor :job_queue, :on_error, :max_retries

    def initialize
      @store_adapter = :memory
      @store_options = {}
      @observers = []
      @job_queue = :default
      @on_error = :retry
      @max_retries = 3
    end
  end

  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration) if block_given?
    end

    def configure_store
      yield(store_config = {}) if block_given?
      
      configuration.store_adapter = store_config[:adapter] if store_config[:adapter]
      configuration.store_options = store_config[:options] if store_config[:options]
    end

    def configure_observers
      yield(configuration.observers) if block_given?
    end

    def store
      case configuration.store_adapter.to_sym
      when :redis
        require_relative 'stores/redis'
        LanggraphrbRails::Stores::RedisStore.new(configuration.store_options)
      else
        LangGraphRB::Stores::InMemoryStore.new
      end
    end
  end
end
