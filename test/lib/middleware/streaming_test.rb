require "test_helper"
require "langgraphrb_rails/middleware/streaming"

module LanggraphrbRails
  module Middleware
    class StreamingTest < ActiveSupport::TestCase
      class MockApp
        def call(env)
          [200, {"Content-Type" => "text/plain"}, ["Mock App Response"]]
        end
      end
      
      class MockRequest
        attr_reader :params
        
        def initialize(params = {})
          @params = params
        end
      end
      
      class MockGraph
        def self.stream(input, options = {})
          yield({ state: { response: "First response" }, completed: false })
          yield({ state: { response: "Final response" }, completed: true })
        end
      end
      
      setup do
        @app = MockApp.new
        @middleware = Streaming.new(@app)
      end
      
      test "passes through non-streaming requests" do
        env = { "PATH_INFO" => "/some/other/path" }
        status, headers, body = @middleware.call(env)
        
        assert_equal 200, status
        assert_equal "text/plain", headers["Content-Type"]
        assert_equal ["Mock App Response"], body
      end
      
      test "handles streaming requests" do
        env = { 
          "PATH_INFO" => "/langgraph_rb/stream",
          "rack.input" => StringIO.new,
          "QUERY_STRING" => "graph_class=LanggraphrbRails::Middleware::StreamingTest::MockGraph&input=test"
        }
        
        # Mock Rack::Request
        rack_request = MockRequest.new({
          "graph_class" => "LanggraphrbRails::Middleware::StreamingTest::MockGraph",
          "input" => "test"
        })
        Rack::Request.stub :new, rack_request do
          status, headers, body = @middleware.call(env)
          
          assert_equal 200, status
          assert_equal "text/event-stream", headers["Content-Type"]
          assert_equal "no-cache", headers["Cache-Control"]
          assert_equal "keep-alive", headers["Connection"]
          
          # Test the streaming body
          output = []
          body.each { |chunk| output << chunk }
          
          assert_equal 2, output.size
          assert_match /data: .*"state":{"response":"First response"}.*"completed":false/, output[0]
          assert_match /data: .*"state":{"response":"Final response"}.*"completed":true/, output[1]
        end
      end
      
      test "returns error for missing parameters" do
        env = { 
          "PATH_INFO" => "/langgraph_rb/stream",
          "rack.input" => StringIO.new
        }
        
        # Mock Rack::Request with missing parameters
        rack_request = MockRequest.new({})
        Rack::Request.stub :new, rack_request do
          status, headers, body = @middleware.call(env)
          
          assert_equal 400, status
          assert_equal "text/plain", headers["Content-Type"]
          assert_equal ["Missing required parameters"], body
        end
      end
      
      test "returns error for non-existent graph class" do
        env = { 
          "PATH_INFO" => "/langgraph_rb/stream",
          "rack.input" => StringIO.new
        }
        
        # Mock Rack::Request with invalid graph class
        rack_request = MockRequest.new({
          "graph_class" => "NonExistentGraph",
          "input" => "test"
        })
        Rack::Request.stub :new, rack_request do
          status, headers, body = @middleware.call(env)
          
          assert_equal 404, status
          assert_equal "text/plain", headers["Content-Type"]
          assert_equal ["Graph class not found"], body
        end
      end
      
      test "handles graph class that doesn't respond to stream" do
        class NonStreamingGraph
          # No stream method defined
          def self.invoke(input, options = {})
            { response: "Test response" }
          end
        end
        
        env = { 
          "PATH_INFO" => "/langgraph_rb/stream",
          "rack.input" => StringIO.new
        }
        
        # Mock Rack::Request with non-streaming graph class
        rack_request = MockRequest.new({
          "graph_class" => "LanggraphrbRails::Middleware::StreamingTest::NonStreamingGraph",
          "input" => "test"
        })
        
        Rack::Request.stub :new, rack_request do
          status, headers, body = @middleware.call(env)
          
          assert_equal 400, status
          assert_equal "text/plain", headers["Content-Type"]
          assert_equal ["Graph class does not support streaming"], body
        end
      end
      
      test "handles exceptions during streaming" do
        class ErrorGraph
          def self.stream(input, options = {})
            raise "Test error"
          end
        end
        
        env = { 
          "PATH_INFO" => "/langgraph_rb/stream",
          "rack.input" => StringIO.new
        }
        
        # Mock Rack::Request with error-raising graph class
        rack_request = MockRequest.new({
          "graph_class" => "LanggraphrbRails::Middleware::StreamingTest::ErrorGraph",
          "input" => "test"
        })
        
        Rack::Request.stub :new, rack_request do
          status, headers, body = @middleware.call(env)
          
          assert_equal 500, status
          assert_equal "text/plain", headers["Content-Type"]
          assert_match /Error during streaming/, body[0]
        end
      end
      
      test "handles custom path configuration" do
        original_path = Streaming.stream_path
        Streaming.stream_path = "/custom/stream/path"
        
        begin
          env = { 
            "PATH_INFO" => "/custom/stream/path",
            "rack.input" => StringIO.new,
            "QUERY_STRING" => "graph_class=LanggraphrbRails::Middleware::StreamingTest::MockGraph&input=test"
          }
          
          # Mock Rack::Request
          rack_request = MockRequest.new({
            "graph_class" => "LanggraphrbRails::Middleware::StreamingTest::MockGraph",
            "input" => "test"
          })
          
          Rack::Request.stub :new, rack_request do
            status, headers, body = @middleware.call(env)
            
            assert_equal 200, status
            assert_equal "text/event-stream", headers["Content-Type"]
          end
        ensure
          Streaming.stream_path = original_path
        end
      end
    end
  end
end
