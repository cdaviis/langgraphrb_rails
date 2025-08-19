# frozen_string_literal: true

class RfpsController < ApplicationController
  def create
    # Assume params[:file] contains path or use ActiveStorage if preferred
    rfp = Attachment.create!(file: params[:file], kind: "rfp", uploaded_by_id: current_user&.id)

    run = LangGraphRB.start!(
      graph: "ProposalDraftGraph",
      context: { "rfp_id" => rfp.id, "user_id" => current_user&.id },
      state: {}
    )

    Langgraph::RunJob.perform_later(run.id)

    render json: { run_id: run.id, status: run.status, current_node: run.current_node }
  end
end
