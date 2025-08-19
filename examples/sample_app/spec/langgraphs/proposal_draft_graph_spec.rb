# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ProposalDraftGraph do
  let(:rfp) { Attachment.create!(file: 'spec/fixtures/rfp.txt', kind: 'rfp') }
  let(:context) { { 'rfp_id' => rfp.id, 'user_id' => 1 } }
  let(:initial_state) { {} }

  describe 'graph execution' do
    it 'processes an RFP through all nodes' do
      # Start a new graph run
      run = LangGraphRB.start!(
        graph: 'ProposalDraftGraph',
        context: context,
        state: initial_state
      )
      
      expect(run).to be_present
      expect(run.status).to eq('queued')
      
      # Process the run directly (without background job)
      result = LangGraphRB.resume!(run.id)
      
      # Update the run record with the result
      run.reload
      run.update(
        state: result[:state],
        current_node: result[:current_node],
        status: result[:terminal] ? :succeeded : :running
      )
      
      # Verify the run completed successfully
      expect(run.status).to eq('succeeded')
      expect(run.state).to have_key('final_proposal')
      expect(run.state['rfp_text']).to be_present
      expect(run.state['proposal_draft']).to be_present
    end
  end
  
  describe 'node execution' do
    let(:parse_rfp_node) { Nodes::ParseRfp.new }
    let(:generate_proposal_node) { Nodes::GenerateProposal.new }
    let(:review_node) { Nodes::ReviewAndFinalize.new }
    
    it 'parses an RFP' do
      result = parse_rfp_node.call(context: context, state: initial_state)
      expect(result[:state]).to have_key('rfp_text')
      expect(result[:state]['rfp_text']).to include('REQUEST FOR PROPOSAL')
    end
    
    it 'generates a proposal draft' do
      state = { 'rfp_text' => 'Sample RFP text' }
      result = generate_proposal_node.call(context: context, state: state)
      expect(result[:state]).to have_key('proposal_draft')
      expect(result[:state]['proposal_draft']).to include('DRAFT')
    end
    
    it 'reviews and finalizes a proposal' do
      state = { 'proposal_draft' => 'Draft proposal content' }
      result = review_node.call(context: context, state: state)
      expect(result[:state]).to have_key('final_proposal')
      expect(result[:state]['final_proposal']).to include('REVIEWED')
      expect(result[:terminal]).to be true
    end
  end
end
