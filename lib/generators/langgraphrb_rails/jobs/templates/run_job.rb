# frozen_string_literal: true

module Langgraph
  class RunJob < ApplicationJob
    queue_as { LanggraphrbRails.configuration.job_queue || :default }
    
    # Include LangSmith tracing if available
    include LangsmithTracedJob if defined?(LangsmithTracedJob)
    
    # Retry options
    retry_on StandardError, wait: :exponentially_longer, attempts: 3
    
    def perform(run_id)
      # Find the run record
      run = LanggraphRun.find_by(id: run_id)
      return unless run
      
      # Mark as running
      run.running!
      
      begin
        # Resume the graph execution
        result = LangGraphRB.resume!(run_id)
        
        # Update the run record with the result
        if result[:terminal]
          run.succeeded!(result[:state])
        else
          # If not terminal, update state and re-queue
          run.update(
            state: result[:state],
            current_node: result[:current_node]
          )
          
          # Re-queue the job to continue processing
          self.class.perform_later(run_id)
        end
      rescue => e
        # Handle errors
        run.failed!(e.message)
        raise # Re-raise to trigger retry mechanism
      end
    end
  end
end
