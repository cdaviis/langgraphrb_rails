require 'rails_helper'
require 'generators/langgraph_rb/controller/controller_generator'

RSpec.describe LanggraphRb::Generators::ControllerGenerator, type: :generator do
  destination File.expand_path("../../../tmp", __dir__)
  
  before do
    prepare_destination
    # Create necessary directories
    FileUtils.mkdir_p(File.join(destination_root, 'app/controllers'))
    FileUtils.mkdir_p(File.join(destination_root, 'app/views'))
    FileUtils.mkdir_p(File.join(destination_root, 'config'))
    
    # Create routes.rb
    File.write(File.join(destination_root, 'config/routes.rb'), 
      "Rails.application.routes.draw do\nend")
  end
  
  describe 'generating a controller' do
    it 'creates controller file with specified actions' do
      run_generator ['chats', 'index', 'create', 'show']
      
      # Check that the controller file was created
      assert_file 'app/controllers/chats_controller.rb'
      
      # Check controller content
      assert_file 'app/controllers/chats_controller.rb' do |content|
        assert_match(/class ChatsController < ApplicationController/, content)
        assert_match(/def index/, content)
        assert_match(/def create/, content)
        assert_match(/def show/, content)
      end
    end
    
    it 'creates view files for each action' do
      run_generator ['chats', 'index', 'show']
      
      # Check that view files were created
      assert_file 'app/views/chats/index.html.erb'
      assert_file 'app/views/chats/show.html.erb'
    end
    
    it 'creates a streaming action when specified' do
      run_generator ['chats', 'index', 'create', '--stream']
      
      # Check that the controller file includes streaming action
      assert_file 'app/controllers/chats_controller.rb' do |content|
        assert_match(/def stream/, content)
        assert_match(/response.headers\['Content-Type'\] = 'text\/event-stream'/, content)
      end
      
      # Check that the streaming view was created
      assert_file 'app/views/chats/stream.html.erb'
    end
    
    it 'adds routes for the controller actions' do
      run_generator ['chats', 'index', 'create', 'show', '--stream']
      
      # Check that routes were added
      assert_file 'config/routes.rb' do |content|
        assert_match(/resources :chats, only: \[:index, :create, :show\]/, content)
        assert_match(/get 'chats\/stream', to: 'chats#stream', as: :stream_chats/, content)
      end
    end
    
    it 'creates a namespaced controller' do
      run_generator ['admin/chats', 'index']
      
      # Check that the controller file was created
      assert_file 'app/controllers/admin/chats_controller.rb'
      
      # Check controller content
      assert_file 'app/controllers/admin/chats_controller.rb' do |content|
        assert_match(/module Admin/, content)
        assert_match(/class ChatsController < ApplicationController/, content)
      end
      
      # Check that view files were created in the namespace
      assert_file 'app/views/admin/chats/index.html.erb'
      
      # Check that routes were added with namespace
      assert_file 'config/routes.rb' do |content|
        assert_match(/namespace :admin do/, content)
        assert_match(/resources :chats, only: \[:index\]/, content)
      end
    end
  end
end
