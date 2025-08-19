# Example LangGraphRB graph for Rails applications
# This is a simple example of how to define a graph in your Rails app
# You can create more graphs in the app/graphs directory

class ExampleGraph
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
      # Create a state with message history
      initial_state = LangGraphRB::State.new(
        { messages: [] },
        { messages: LangGraphRB::State.add_messages }
      )
      
      # Create the graph
      graph = LangGraphRB::Graph.new(state_class: LangGraphRB::State) do
        # Define nodes
        node :receive_input do |state|
          Rails.logger.info "User input received: #{state[:input]}"
          {
            messages: [{ role: 'user', content: state[:input] }],
            last_user_message: state[:input]
          }
        end
        
        node :process_message do |state|
          user_message = state[:last_user_message].to_s.downcase
          
          intent = case user_message
                  when /hello|hi|hey/
                    'greeting'
                  when /bye|goodbye|exit/
                    'farewell'
                  else
                    'general_chat'
                  end
          
          Rails.logger.info "Detected intent: #{intent}"
          
          {
            intent: intent,
            messages: [{ role: 'system', content: "Intent detected: #{intent}" }]
          }
        end
        
        node :generate_response do |state|
          response = case state[:intent]
                    when 'greeting'
                      "Hello! How can I help you today?"
                    when 'farewell'
                      "Goodbye! Have a great day!"
                    else
                      "That's interesting! Tell me more."
                    end
          
          Rails.logger.info "Bot response: #{response}"
          
          {
            messages: [{ role: 'assistant', content: response }],
            response: response
          }
        end
        
        # Define edges
        set_entry_point :receive_input
        edge :receive_input, :process_message
        edge :process_message, :generate_response
        set_finish_point :generate_response
      end
      
      # Compile the graph
      graph.compile!
    end
  end
end
