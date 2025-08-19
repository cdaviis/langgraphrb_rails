# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/tracing_generator'

RSpec.describe LanggraphrbRails::Generators::TracingGenerator, type: :generator do
  destination File.expand_path("../../tmp", __dir__)
  
  before do
    prepare_destination
    
    # Mock Rails constant
    unless defined?(Rails)
      class Rails
        def self.root
          Pathname.new(destination_root)
        end
        
        def self.env
          'test'
        end
      end
    end
    
    # Create initializer file
    FileUtils.mkdir_p(File.join(destination_root, 'config', 'initializers'))
    File.write(
      File.join(destination_root, 'config', 'initializers', 'langgraphrb_rails.rb'),
      "LanggraphrbRails.configure do |config|\n  # Configuration\nend"
    )
  end
  
  describe "generator" do
    # Mock the gem_available? method to return true
    before do
      allow_any_instance_of(LanggraphrbRails::Generators::TracingGenerator).to(
        receive(:gem_available?).with('langsmithrb_rails').and_return(true)
      )
      run_generator
    end
    
    it "creates the traced concern file" do
      assert_file "app/models/concerns/langsmith_traced.rb" do |content|
        assert_match(/module LangsmithTraced/, content)
        assert_match(/extend ActiveSupport::Concern/, content)
        assert_match(/def trace\(name:, type: "chain", meta: {}\)/, content)
      end
    end
    
    it "updates the initializer file" do
      assert_file "config/initializers/langgraphrb_rails.rb" do |content|
        assert_match(/Configure LangSmith tracing/, content)
        assert_match(/config.observers << LangsmithrbRails::Observer.new/, content)
      end
    end
    
    it "creates or updates the .env.sample file" do
      assert_file ".env.sample" do |content|
        assert_match(/LANGSMITH_API_KEY/, content)
        assert_match(/LANGSMITH_PROJECT/, content)
      end
    end
  end
  
  describe "when langsmithrb_rails gem is not available" do
    before do
      allow_any_instance_of(LanggraphrbRails::Generators::TracingGenerator).to(
        receive(:gem_available?).with('langsmithrb_rails').and_return(false)
      )
    end
    
    it "exits with an error message" do
      expect { run_generator }.to raise_error(SystemExit)
    end
  end
end
