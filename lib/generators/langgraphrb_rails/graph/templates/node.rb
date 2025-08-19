# frozen_string_literal: true

class Nodes::<%= node_class_name(@node_name) %> < LangGraphRB::Node
  # Include LangSmith tracing if available
  include LangsmithTraced if defined?(LangsmithTraced)
  
  def call(context:, state:)
    # TODO: Implement <%= @node_name %> logic
    
    # Example:
    # result = "Processed by <%= @node_name %>"
    
    # Return the updated state
    ok state: state.merge("<%= @node_name %>_result" => "Processed")
  end
end
