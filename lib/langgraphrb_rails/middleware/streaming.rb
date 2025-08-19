module LanggraphrbRails
  module Middleware
    class Streaming
      def initialize(app)
        @app = app
      end
      
      def call(env)
        # Check if this is a LangGraphRB streaming request
        if env["PATH_INFO"].match?(/\/langgraph_rb\/stream/)
          handle_streaming(env)
        else
          @app.call(env)
        end
      end
      
      private
      
      def handle_streaming(env)
        request = Rack::Request.new(env)
        
        # Extract parameters
        graph_class_name = request.params["graph_class"]
        input = request.params["input"]
        thread_id = request.params["thread_id"]
        
        # Validate parameters
        unless graph_class_name && input
          return [400, {"Content-Type" => "text/plain"}, ["Missing required parameters"]]
        end
        
        # Find the graph class
        begin
          graph_class = graph_class_name.constantize
        rescue NameError
          return [404, {"Content-Type" => "text/plain"}, ["Graph class not found"]]
        end
        
        # Set up streaming response
        [200, {
          "Content-Type" => "text/event-stream",
          "Cache-Control" => "no-cache",
          "Connection" => "keep-alive"
        }, StreamingBody.new(graph_class, input, thread_id)]
      end
      
      class StreamingBody
        def initialize(graph_class, input, thread_id = nil)
          @graph_class = graph_class
          @input = input
          @thread_id = thread_id || SecureRandom.hex(8)
        end
        
        def each
          # Create a store for persistence
          store = LanggraphrbRails.create_store
          
          # Stream the graph execution
          @graph_class.stream(
            { input: @input },
            store: store,
            thread_id: @thread_id
          ) do |step_result|
            # Format as server-sent event
            yield "data: #{step_result.to_json}\n\n"
            
            # Close the connection when completed
            break if step_result[:completed]
          end
        rescue => e
          # Send error as event
          yield "data: #{{ error: e.message }.to_json}\n\n"
        end
      end
    end
  end
end
