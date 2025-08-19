# frozen_string_literal: true

class <%= class_name %>Controller < ApplicationController
<% actions.each do |action| -%>
  def <%= action %>
<% if action == "index" -%>
    @runs = LanggraphRun.where(graph: "<%= class_name %>Graph").recent.limit(10)
<% elsif action == "show" -%>
    @run = LanggraphRun.find(params[:id])
<% elsif action == "create" -%>
    # Start a new graph run
    run = LangGraphRB.start!(
      graph: "<%= class_name %>Graph",
      context: { user_id: current_user&.id },
      state: {}
    )
    
    # Process the run in the background
    Langgraph::RunJob.perform_later(run.id)
    
    respond_to do |format|
      format.html { redirect_to <%= singular_table_name %>_path(run), notice: "Graph run started." }
      format.json { render json: { run_id: run.id, status: run.status, current_node: run.current_node } }
    end
<% else -%>
    # TODO: Implement <%= action %> action
<% end -%>
  end
<% end -%>
end
