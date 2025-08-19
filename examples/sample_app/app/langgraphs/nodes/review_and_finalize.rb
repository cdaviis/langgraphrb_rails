# frozen_string_literal: true

class Nodes::ReviewAndFinalize < LangGraphRB::Node
  def call(context:, state:)
    reviewed = state["proposal_draft"].to_s + " [REVIEWED]"
    Document = Struct.new(:kind, :body, :author_id) # stub record for demo
    Document.new("proposal", reviewed, context["user_id"])
    ok state: state.merge("final_proposal" => reviewed), terminal: true
  end
end
