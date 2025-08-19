# LangGraphRB Rails Integration
# This initializer configures LangGraphRB for use with Rails

# Load configuration from config/langgraph_rb.yml
config_file = Rails.root.join('config', 'langgraph_rb.yml')
if File.exist?(config_file)
  config = YAML.load(ERB.new(File.read(config_file)).result)[Rails.env]
  LanggraphrbRails.configure do |c|
    config.each do |key, value|
      c.send("#{key}=", value) if c.respond_to?("#{key}=")
    end
  end
end

# Auto-load all graph definitions in app/graphs
Rails.application.config.to_prepare do
  Dir.glob(Rails.root.join('app', 'graphs', '**', '*.rb')).each do |file|
    require_dependency file
  end
end

# Configure default store
# By default, LangGraphRB uses an in-memory store
# You can configure it to use Redis or another store here
# 
# Example:
# LanggraphrbRails.configure_store do |store_config|
#   store_config.adapter = :redis
#   store_config.options = { url: ENV['REDIS_URL'] }
# end

# Configure default observers
# LanggraphrbRails.configure_observers do |observers|
#   observers << LangGraphRB::Observers::Logger.new
# end
