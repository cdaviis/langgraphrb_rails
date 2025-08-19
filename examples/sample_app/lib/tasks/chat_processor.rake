namespace :langgraph_rb do
  namespace :chat_processor do
    desc "Process pending chat tasks"
    task process: :environment do
      # Example implementation:
      # Get pending messages from your data source
      pending_messages = PendingMessage.where(status: 'pending').limit(100)
      
      puts "Processing #{pending_messages.count} pending messages..."
      
      # Process each message with LangGraphRB
      pending_messages.each do |message|
        begin
          # Create a store for persistence
          store = LanggraphrbRails.create_store
          
          # Process the message with your graph
          result = ChatGraph.invoke(
            message.content,
            context: { message_id: message.id },
            store: store,
            thread_id: message.thread_id || SecureRandom.hex(8)
          )
          
          # Update the message with the result
          message.update!(
            status: 'completed',
            response: result[:response],
            thread_id: result[:thread_id]
          )
          
          puts "Processed message #{message.id}: #{result[:response].truncate(50)}"
        rescue => e
          Rails.logger.error "Error processing message #{message.id}: #{e.message}"
          message.update(status: 'error', error_message: e.message)
          puts "Error processing message #{message.id}: #{e.message}"
        end
      end
      
      puts "Finished processing messages"
    end
    
    desc "Clean up expired chat states"
    task cleanup: :environment do
      # Delete old graph states
      expired_count = GraphState.expired.count
      puts "Cleaning up #{expired_count} expired graph states..."
      
      GraphState.expired.destroy_all
      
      # Clean up expired states from the store
      if defined?(GraphState)
        store = LanggraphrbRails::Stores::ActiveRecordStore.new(model: GraphState)
        store.cleanup_expired
      end
      
      puts "Cleaned up #{expired_count} expired graph states"
    end
  end
end
