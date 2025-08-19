# frozen_string_literal: true

class ProposalDraftGraph
  include LangGraphRB::Graph
  
  node :parse_rfp, to: :generate_proposal
  node :generate_proposal, to: :review_and_finalize
  node :review_and_finalize, terminal: true
end
