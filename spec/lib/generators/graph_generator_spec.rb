require 'rails_helper'
require 'generators/langgraph_rb/graph/graph_generator'

RSpec.describe LanggraphRb::Generators::GraphGenerator, type: :generator do
  destination File.expand_path("../../../tmp", __dir__)
  
  before do
    prepare_destination
    # Create app/graphs directory
    FileUtils.mkdir_p(File.join(destination_root, 'app/graphs'))
  end
  
  describe 'generating a graph' do
    it 'creates a graph file with correct class name' do
      run_generator ['chat']
      
      # Check that the file was created
      assert_file 'app/graphs/chat_graph.rb'
      
      # Check file content
      assert_file 'app/graphs/chat_graph.rb' do |content|
        assert_match(/class ChatGraph/, content)
        assert_match(/def self\.invoke/, content)
        assert_match(/def self\.stream/, content)
      end
    end
    
    it 'creates a namespaced graph file' do
      run_generator ['admin/chat']
      
      # Check that the file was created
      assert_file 'app/graphs/admin/chat_graph.rb'
      
      # Check file content
      assert_file 'app/graphs/admin/chat_graph.rb' do |content|
        assert_match(/module Admin/, content)
        assert_match(/class ChatGraph/, content)
      end
    end
    
    it 'creates a test file for the graph' do
      run_generator ['chat', '--test']
      
      # Check that the test file was created
      assert_file 'test/graphs/chat_graph_test.rb'
      
      # Check test file content
      assert_file 'test/graphs/chat_graph_test.rb' do |content|
        assert_match(/class ChatGraphTest < ActiveSupport::TestCase/, content)
        assert_match(/test "should invoke"/, content)
      end
    end
  end
end
