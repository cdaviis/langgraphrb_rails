# frozen_string_literal: true

class LanggraphRunsController < ApplicationController
  def show
    @run = LanggraphRun.find(params[:id])
    
    respond_to do |format|
      format.html
      format.json { render json: @run.as_json(include: [:state, :context]) }
    end
  end
end
