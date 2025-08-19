class <%= job_class_name %> < ApplicationJob
  queue_as :default

  def perform(input, options = {})
    # Create a store for persistence
    store = LanggraphrbRails.create_store
    
    # Generate a thread ID or use the provided one
    thread_id = options[:thread_id] || SecureRandom.hex(8)
    
    # Process with the graph
    result = <%= graph_class_name %>.invoke(
      { input: input },
      context: options[:context],
      store: store,
      thread_id: thread_id
    )
    
    # Handle the result
    if options[:callback]
      # If a callback is provided, call it with the result
      callback_method = options[:callback].to_sym
      if respond_to?(callback_method)
        send(callback_method, result)
      end
    end
    
    # Return the result
    result
  end
  
  # Example callback method
  def on_complete(result)
    # Handle the completed result
    # For example, send a notification, update a record, etc.
    Rails.logger.info "Job completed with result: #{result[:response]}"
  end
end
