require 'rails_helper'
require 'generators/langgraph_rb/install/install_generator'

RSpec.describe LanggraphRb::Generators::InstallGenerator, type: :generator do
  destination File.expand_path("../../../tmp", __dir__)
  
  before do
    prepare_destination
    # Create necessary directories
    FileUtils.mkdir_p(File.join(destination_root, 'config/initializers'))
    FileUtils.mkdir_p(File.join(destination_root, 'config'))
  end
  
  describe 'installation' do
    it 'creates configuration files' do
      run_generator
      
      # Check that the configuration files were created
      assert_file 'config/langgraph_rb.yml'
      assert_file 'config/initializers/langgraph_rb.rb'
      
      # Check configuration content
      assert_file 'config/langgraph_rb.yml' do |content|
        assert_match(/development:/, content)
        assert_match(/store:/, content)
        assert_match(/adapter: memory/, content)
        assert_match(/production:/, content)
        assert_match(/adapter: redis/, content)
      end
      
      # Check initializer content
      assert_file 'config/initializers/langgraph_rb.rb' do |content|
        assert_match(/LanggraphrbRails.configure do |config|/, content)
        assert_match(/config.store_adapter = Rails.application.config_for/, content)
      end
    end
    
    it 'creates app/graphs directory' do
      run_generator
      
      # Check that the directory was created
      assert_directory 'app/graphs'
    end
    
    it 'creates an example graph' do
      run_generator
      
      # Check that the example graph was created
      assert_file 'app/graphs/example_graph.rb'
      
      # Check example graph content
      assert_file 'app/graphs/example_graph.rb' do |content|
        assert_match(/class ExampleGraph/, content)
        assert_match(/def self.invoke/, content)
        assert_match(/def self.stream/, content)
      end
    end
    
    it 'skips example graph when --skip-example option is provided' do
      run_generator ['--skip-example']
      
      # Check that the example graph was not created
      assert_no_file 'app/graphs/example_graph.rb'
    end
    
    it 'adds middleware to application.rb when --middleware option is provided' do
      # Create application.rb
      FileUtils.mkdir_p(File.join(destination_root, 'config'))
      File.write(File.join(destination_root, 'config/application.rb'), 
        "module TestApp\n  class Application < Rails::Application\n  end\nend")
      
      run_generator ['--middleware']
      
      # Check that middleware was added
      assert_file 'config/application.rb' do |content|
        assert_match(/config.middleware.use LanggraphrbRails::Middleware::Streaming/, content)
      end
    end
  end
end
