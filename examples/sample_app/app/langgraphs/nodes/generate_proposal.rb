# frozen_string_literal: true

class Nodes::GenerateProposal < LangGraphRB::Node
  include LangsmithTraced if defined?(LangsmithTraced)

  def call(context:, state:)
    draft = if defined?(LangsmithTraced)
      trace(name: "generate_proposal", type: "llm", meta: { input: state["rfp_text"] }) do
        "DRAFT: #{state['rfp_text'][0..80]}..."
      end
    else
      "DRAFT: #{state['rfp_text'][0..80]}..."
    end
    ok state: state.merge("proposal_draft" => draft)
  end
end
