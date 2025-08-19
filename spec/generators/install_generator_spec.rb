# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/install_generator'

RSpec.describe LanggraphrbRails::Generators::InstallGenerator, type: :generator do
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
  end
  
  describe "generator" do
    before { run_generator }
    
    it "creates the initializer file" do
      assert_file "config/initializers/langgraphrb_rails.rb" do |content|
        assert_match(/LanggraphrbRails.configure do \|config\|/, content)
        assert_match(/Rails.autoloaders.main.push_dir/, content)
      end
    end
    
    it "creates the config file" do
      assert_file "config/langgraphrb_rails.yml" do |content|
        assert_match(/store:/, content)
        assert_match(/adapter: active_record/, content)
        assert_match(/job:/, content)
        assert_match(/queue: langgraph/, content)
      end
    end
    
    it "creates the example graph file" do
      assert_file "app/langgraphs/example_graph.rb" do |content|
        assert_match(/class ExampleGraph/, content)
        assert_match(/include LangGraphRB::Graph/, content)
      end
    end
    
    it "creates the langgraphs directories" do
      assert_directory "app/langgraphs"
      assert_directory "app/langgraphs/nodes"
    end
  end
end
