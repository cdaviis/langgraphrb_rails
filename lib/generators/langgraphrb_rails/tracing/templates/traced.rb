# frozen_string_literal: true

# Include this concern in your LangGraphRB nodes to enable LangSmith tracing
module LangsmithTraced
  extend ActiveSupport::Concern

  # Trace a block of code with LangSmith
  def trace(name:, type: "chain", meta: {})
    return yield unless defined?(LangsmithrbRails) && LangsmithrbRails.configured?
    
    tracer = LangsmithrbRails.tracer
    
    # Create a new trace
    tracer.trace(name: name, type: type, meta: meta) do |run|
      # Execute the block and capture the result
      result = yield
      
      # Add the output to the trace
      run.add_output(result)
      
      # Return the result
      result
    end
  end
  
  # Override the call method to automatically trace node execution
  def call_with_tracing(context:, state:)
    return call_without_tracing(context: context, state: state) unless defined?(LangsmithrbRails) && LangsmithrbRails.configured?
    
    # Get the node name from the class
    node_name = self.class.name.demodulize.underscore
    
    # Create a trace for this node
    trace(name: node_name, type: "node", meta: { context: context, input_state: state }) do
      # Call the original method
      call_without_tracing(context: context, state: state)
    end
  end
  
  included do
    # Alias the original call method
    alias_method :call_without_tracing, :call
    alias_method :call, :call_with_tracing
  end
end
