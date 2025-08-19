require 'rails_helper'
require 'langgraphrb_rails/railtie'

RSpec.describe LanggraphrbRails::Railtie do
  it 'is defined as a Rails railtie' do
    expect(described_class.ancestors).to include(Rails::Railtie)
  end
  
  describe 'initializers' do
    let(:app) do
      Class.new do
        def self.config
          @config ||= OpenStruct.new(
            autoload_paths: [],
            eager_load_paths: [],
            assets: OpenStruct.new(
              paths: []
            )
          )
        end
        
        def self.paths
          @paths ||= {
            'app/graphs' => ['app/graphs'],
            'lib/tasks' => ['lib/tasks']
          }
        end
        
        def self.root
          Pathname.new(Dir.pwd)
        end
      end
    end
    
    it 'sets up autoload paths' do
      initializer = described_class.initializers.find { |i| i.name == 'langgraphrb_rails.setup' }
      expect(initializer).not_to be_nil
      
      # Mock ActionView::Base for testing
      original_include = ActionView::Base.method(:include)
      included_modules = []
      
      ActionView::Base.define_singleton_method(:include) do |mod|
        included_modules << mod
        original_include.call(mod)
      end
      
      begin
        initializer.run(app)
        
        # Check that app/graphs was added to autoload paths
        expect(app.config.autoload_paths).to include('app/graphs')
        expect(app.config.eager_load_paths).to include('app/graphs')
        
        # Check that the helper was included
        expect(included_modules).to include(LanggraphrbRails::Helper)
      ensure
        # Restore original method
        ActionView::Base.singleton_class.send(:define_method, :include, original_include)
      end
    end
    
    it 'sets up asset paths' do
      initializer = described_class.initializers.find { |i| i.name == 'langgraphrb_rails.assets' }
      expect(initializer).not_to be_nil
      
      initializer.run(app)
      
      # Check that asset paths were added
      expect(app.config.assets.paths.size).to eq(2)
      expect(app.config.assets.paths.first.to_s).to include('stylesheets')
      expect(app.config.assets.paths.last.to_s).to include('javascripts')
    end
  end
end
