class ChatGraph
  include LangGraphRB::Graph
  
  # Define your nodes
  def self.define_nodes
    {
      generate_response: ->(state, context) {
        # In a real application, you would call an LLM API here
        # For example:
        # client = OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
        # response = client.chat(
        #   parameters: {
        #     model: "gpt-3.5-turbo",
        #     messages: [{ role: "user", content: state[:input] }]
        #   }
        # )
        # llm_response = response.dig("choices", 0, "message", "content")
        
        # For demo purposes, we'll just echo the input
        llm_response = "You said: #{state[:input]}"
        
        # Get previous messages or initialize
        messages = state[:messages] || []
        
        # Add user message and assistant response to history
        messages << { role: 'user', content: state[:input] }
        messages << { role: 'assistant', content: llm_response }
        
        # Return updated state
        state.merge(
          response: llm_response,
          messages: messages
        )
      }
    }
  end
  
  # Define your edges
  def self.define_edges
    {
      generate_response: :END
    }
  end
  
  # Define your graph
  def self.build
    LangGraphRB::Graph.build(
      nodes: define_nodes,
      edges: define_edges,
      entry_point: :generate_response
    )
  end
  
  # Create a singleton instance of the graph
  def self.instance
    @instance ||= build
  end
  
  # Invoke the graph with input
  def self.invoke(input, options = {})
    # Create initial state
    state = { input: input }
    
    # Get previous state if thread_id is provided
    if options[:thread_id] && options[:store]&.exists?(options[:thread_id])
      previous_state = options[:store].get(options[:thread_id])
      state = state.merge(messages: previous_state[:messages]) if previous_state[:messages]
    end
    
    # Get options
    context = options[:context] || {}
    store = options[:store] || LanggraphrbRails.create_store
    thread_id = options[:thread_id] || SecureRandom.hex(8)
    
    # Run the graph
    result = instance.invoke(
      state,
      context: context,
      store: store,
      thread_id: thread_id
    )
    
    # Return the result and thread_id for reference
    {
      response: result[:response],
      messages: result[:messages],
      thread_id: thread_id
    }
  end
  
  # Stream the graph execution
  def self.stream(input, options = {})
    # Create initial state
    state = { input: input }
    
    # Get previous state if thread_id is provided
    if options[:thread_id] && options[:store]&.exists?(options[:thread_id])
      previous_state = options[:store].get(options[:thread_id])
      state = state.merge(messages: previous_state[:messages]) if previous_state[:messages]
    end
    
    # Get options
    context = options[:context] || {}
    store = options[:store] || LanggraphrbRails.create_store
    thread_id = options[:thread_id] || SecureRandom.hex(8)
    
    # Stream the graph execution
    instance.stream(
      state,
      context: context,
      store: store,
      thread_id: thread_id
    ) do |step|
      yield step.merge(thread_id: thread_id)
    end
  end
end
