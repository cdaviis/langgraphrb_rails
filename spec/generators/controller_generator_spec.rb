# frozen_string_literal: true

require 'spec_helper'
require 'generators/langgraphrb_rails/controller_generator'

RSpec.describe LanggraphrbRails::Generators::ControllerGenerator, type: :generator do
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
  
  describe "generator with actions" do
    before { run_generator ["graphs", "index", "show", "create"] }
    
    it "creates the controller file" do
      assert_file "app/controllers/graphs_controller.rb" do |content|
        assert_match(/class GraphsController < ApplicationController/, content)
        assert_match(/def index/, content)
        assert_match(/def show/, content)
        assert_match(/def create/, content)
      end
    end
    
    it "creates view files" do
      assert_file "app/views/graphs/index.html.erb"
      assert_file "app/views/graphs/show.html.erb"
      assert_file "app/views/graphs/create.html.erb"
    end
  end
  
  describe "generator without actions" do
    before { run_generator ["graphs"] }
    
    it "creates the controller file without actions" do
      assert_file "app/controllers/graphs_controller.rb" do |content|
        assert_match(/class GraphsController < ApplicationController/, content)
        assert_no_match(/def index/, content)
      end
    end
    
    it "doesn't create view files" do
      assert_no_file "app/views/graphs/index.html.erb"
    end
  end
end
