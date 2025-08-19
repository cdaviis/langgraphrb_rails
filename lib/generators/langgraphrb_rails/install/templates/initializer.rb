# frozen_string_literal: true

# LanggraphrbRails configuration
LanggraphrbRails.configure do |config|
  # Configure the store adapter (memory, redis, active_record)
  # config.store_adapter = Rails.env.production? ? :redis : :memory
  
  # Configure the store options
  # config.store_options = {
  #   ttl: 3600, # TTL in seconds (for Redis and ActiveRecord stores)
  #   namespace: 'langgraphrb' # Namespace for Redis keys
  # }
  
  # Configure error handling
  # config.on_error = :retry # Options: :retry, :fail
  # config.max_retries = 3
  
  # Configure job queue
  # config.job_queue = :langgraphrb
end

# Load environment-specific configuration
config_file = Rails.root.join('config', 'langgraphrb_rails.yml')
if File.exist?(config_file)
  config = YAML.load(ERB.new(File.read(config_file)).result)[Rails.env]
  LanggraphrbRails.configure_from_hash(config) if config
end
