# frozen_string_literal: true

# Load configuration from YAML
config_file = Rails.root.join('config', 'langgraphrb_rails.yml')
if File.exist?(config_file)
  config = YAML.load_file(config_file)[Rails.env]
  LanggraphrbRails.configure_from_hash(config)
end

# Configure LanggraphRB Rails
LanggraphrbRails.configure do |config|
  # Configure LangSmith tracing if available
  if defined?(LangsmithrbRails) && ENV['LANGSMITH_API_KEY'].present?
    config.observers << LangsmithrbRails::Observer.new(
      api_key: ENV['LANGSMITH_API_KEY'],
      project_name: ENV.fetch('LANGSMITH_PROJECT', 'langgraph-rails-example')
    )
  end
end

# Set up autoload paths for graph nodes
Rails.application.config.to_prepare do
  Rails.autoloaders.main.push_dir(Rails.root.join('app', 'langgraphs'))
  Rails.autoloaders.main.push_dir(Rails.root.join('app', 'langgraphs', 'nodes'))
end
