# <%= graph_class_name %> - LangGraphRB graph
# Generated with langgraphrb_rails

class <%= graph_class_name %>
  # Define a singleton instance for easy access
  class << self
    def instance
      @instance ||= build_graph
    end
    
    def invoke(input = {}, context: nil)
      instance.invoke(input, context: context)
    end
    
    def stream(input = {}, context: nil, &block)
      instance.stream(input, context: context, &block)
    end
    
    private
    
    def build_graph
      # Define your state schema and reducers here
      initial_state = LangGraphRB::State.new(
        { messages: [] },
        { messages: LangGraphRB::State.add_messages }
      )
      
      # Create the graph
      graph = LangGraphRB::Graph.new(state_class: LangGraphRB::State) do
        # Define your nodes here
        node :receive_input do |state|
          Rails.logger.info "Processing input in <%= graph_class_name %>"
          {
            messages: [{ role: 'user', content: state[:input] }],
            input_processed: true
          }
        end
        
        node :process do |state|
          # Add your processing logic here
          {
            processed: true,
            result: "Processed: #{state[:input]}"
          }
        end
        
        node :respond do |state|
          # Generate a response
          response = "This is a response from <%= graph_class_name %>"
          
          {
            messages: [{ role: 'assistant', content: response }],
            response: response
          }
        end
        
        # Define your edges here
        set_entry_point :receive_input
        edge :receive_input, :process
        edge :process, :respond
        set_finish_point :respond
      end
      
      # Compile the graph
      graph.compile!
    end
  end
end
