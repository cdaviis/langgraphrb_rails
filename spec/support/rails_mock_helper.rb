module RailsMockHelper
  # Mock Rails.root
  def mock_rails_root
    allow(Rails).to receive(:root).and_return(Pathname.new(File.join(File.dirname(__FILE__), '..', 'dummy')))
  end

  # Mock Rails.env
  def mock_rails_env(environment = 'test')
    allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new(environment))
  end

  # Mock Rails.application
  def mock_rails_application
    application = double('application')
    config = double('config')
    allow(config).to receive(:eager_load_paths).and_return([])
    allow(config).to receive(:autoload_paths).and_return([])
    allow(application).to receive(:config).and_return(config)
    allow(Rails).to receive(:application).and_return(application)
  end

  # Setup all Rails mocks
  def setup_rails_mocks(environment = 'test')
    mock_rails_root
    mock_rails_env(environment)
    mock_rails_application
  end
end
