module DummyAppHelper
  # Create minimal directory structure for testing
  def setup_dummy_directories
    base_dir = File.join(File.dirname(__FILE__), '..', 'dummy')
    
    # Create directories
    dirs = [
      'app',
      'app/langgraphs',
      'app/langgraph_nodes',
      'app/models',
      'app/jobs',
      'app/controllers',
      'config',
      'config/initializers',
      'db/migrate',
      'lib/tasks'
    ]
    
    dirs.each do |dir|
      full_path = File.join(base_dir, dir)
      FileUtils.mkdir_p(full_path) unless File.directory?(full_path)
    end
    
    base_dir
  end
  
  # Clean up dummy directories after tests
  def cleanup_dummy_directories
    base_dir = File.join(File.dirname(__FILE__), '..', 'dummy')
    FileUtils.rm_rf(base_dir) if File.directory?(base_dir)
  end
  
  # Create a test file in the dummy app
  def create_dummy_file(relative_path, content)
    base_dir = File.join(File.dirname(__FILE__), '..', 'dummy')
    full_path = File.join(base_dir, relative_path)
    
    # Ensure directory exists
    FileUtils.mkdir_p(File.dirname(full_path))
    
    # Write file
    File.open(full_path, 'w') do |file|
      file.write(content)
    end
    
    full_path
  end
end
