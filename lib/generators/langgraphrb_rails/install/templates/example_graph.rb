# frozen_string_literal: true

# Example graph demonstrating LanggraphRB integration with Rails
class ExampleGraph
  include LangGraphRB::Graph
  
  # Define nodes and edges
  node :start, to: :process
  node :process, to: :finish
  node :finish, terminal: true
  
  # You can also define conditional edges:
  # node :process do |state|
  #   if state["needs_review"]
  #     :review
  #   else
  #     :finish
  #   end
  # end
end

# Define your nodes in app/langgraphs/nodes/
# Example:
#
# class Nodes::Start < LangGraphRB::Node
#   def call(context:, state:)
#     # Initialize state with input
#     ok state: state.merge("message" => "Processing started")
#   end
# end
#
# class Nodes::Process < LangGraphRB::Node
#   def call(context:, state:)
#     # Process the input
#     ok state: state.merge("processed" => true)
#   end
# end
#
# class Nodes::Finish < LangGraphRB::Node
#   def call(context:, state:)
#     # Finalize and return result
#     ok state: state.merge("completed" => true), terminal: true
#   end
# end
