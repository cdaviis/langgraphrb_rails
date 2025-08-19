namespace :langgraph_rb do
  namespace :<%= task_name %> do
    desc "Process pending <%= class_name %> tasks"
    task process: :environment do
      # Your task implementation goes here
      # Example:
      # 
      # require 'langgraphrb_rails'
      # 
      # # Get pending tasks from your data source
      # pending_tasks = YourModel.where(status: 'pending')
      # 
      # # Process each task with LangGraphRB
      # pending_tasks.each do |task|
      #   begin
      #     # Create a store for persistence
      #     store = LanggraphrbRails.create_store
      #     
      #     # Process the task with your graph
      #     result = <%= class_name %>Graph.invoke(
      #       { input: task.input },
      #       context: { task_id: task.id },
      #       store: store,
      #       thread_id: task.thread_id || SecureRandom.hex(8)
      #     )
      #     
      #     # Update the task with the result
      #     task.update!(
      #       status: 'completed',
      #       result: result[:response],
      #       thread_id: result[:thread_id]
      #     )
      #   rescue => e
      #     Rails.logger.error "Error processing task #{task.id}: #{e.message}"
      #     task.update(status: 'error', error_message: e.message)
      #   end
      # end
      
      puts "Processed <%= class_name %> tasks"
    end
    
    desc "Clean up expired <%= class_name %> tasks"
    task cleanup: :environment do
      # Example cleanup task
      # 
      # # Delete old tasks
      # YourModel.where('created_at < ?', 30.days.ago).delete_all
      # 
      # # Clean up expired states from the store
      # if defined?(GraphState)
      #   store = LanggraphrbRails::Stores::ActiveRecordStore.new(model: GraphState)
      #   store.cleanup_expired
      # end
      
      puts "Cleaned up <%= class_name %> tasks"
    end
  end
end
