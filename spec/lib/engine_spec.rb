require 'rails_helper'
require 'langgraphrb_rails/engine'

RSpec.describe LanggraphrbRails::Engine do
  it 'is defined as a Rails engine' do
    expect(described_class.ancestors).to include(Rails::Engine)
  end
  
  it 'isolates its namespace' do
    expect(described_class.isolated?).to be true
  end
  
  it 'sets the proper engine name' do
    expect(described_class.engine_name).to eq('langgraphrb_rails')
  end
  
  describe 'initializers' do
    let(:app) do
      Class.new do
        def self.config
          @config ||= OpenStruct.new(
            assets: OpenStruct.new(
              precompile: []
            )
          )
        end
      end
    end
    
    it 'registers asset paths' do
      initializer = described_class.initializers.find { |i| i.name == 'langgraphrb_rails.assets' }
      expect(initializer).not_to be_nil
      
      initializer.run(app)
      
      expect(app.config.assets.precompile).to include(/langgraphrb_rails\.js$/)
      expect(app.config.assets.precompile).to include(/langgraphrb_rails\.css$/)
    end
  end
  
  describe 'paths' do
    let(:engine) { described_class.instance }
    
    it 'has the expected paths' do
      expect(engine.paths['app/assets']).not_to be_nil
      expect(engine.paths['app/assets/javascripts']).not_to be_nil
      expect(engine.paths['app/assets/stylesheets']).not_to be_nil
      expect(engine.paths['lib/tasks']).not_to be_nil
    end
  end
end
