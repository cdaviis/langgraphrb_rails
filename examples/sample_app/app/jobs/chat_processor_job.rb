class ChatProcessorJob < ApplicationJob
  queue_as :default

  def perform(input, options = {})
    # Create a store for persistence
    store = LanggraphrbRails.create_store
    
    # Generate a thread ID or use the provided one
    thread_id = options[:thread_id] || SecureRandom.hex(8)
    
    # Process with the graph
    result = ChatGraph.invoke(
      input,
      context: options[:context],
      store: store,
      thread_id: thread_id
    )
    
    # You could perform additional actions here, such as:
    # - Sending notifications
    # - Updating other records
    # - Triggering webhooks
    
    # Return the result
    result
  end
  
  # Example callback method that could be used
  def on_complete(result)
    # Handle the completed result
    Rails.logger.info "Chat processing completed with result: #{result[:response]}"
    
    # You could send a notification here
    # NotificationService.send_chat_completion(result[:thread_id])
  end
end
