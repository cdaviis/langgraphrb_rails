# LangGraphRB Rails Sample Application

This is a sample Rails application demonstrating how to use the `langgraphrb_rails` gem to integrate LangGraphRB into a Rails application. It implements a simple proposal drafting workflow that processes RFPs and generates proposal drafts.

## Setup

### Prerequisites

- Ruby 3.0.0 or higher
- Rails 7.0.x (recommended for full compatibility)
- PostgreSQL
- Redis (optional, for production)

### Installation

1. Clone the repository and navigate to the example app directory:

```bash
cd examples/sample_app
```

2. Check the Gemfile and update the gem dependencies if needed:

The Gemfile includes both local path options (commented out) and published gem options. 
By default, it will use the published gems. If you want to use local development versions instead, 
comment out the published gem lines and uncomment the local path lines.

3. Install dependencies:

```bash
bundle install
```

3. Set up the database:

```bash
rails db:create db:migrate
```

4. Start the Rails server:

```bash
rails server
```

5. In a separate terminal, start the background job worker:

```bash
rails jobs:work
```

## Application Structure

### Graph and Nodes

The sample app implements a `ProposalDraftGraph` with three nodes:

1. `ParseRfp` - Reads and processes the RFP document
2. `GenerateProposal` - Creates a draft proposal based on the RFP
3. `ReviewAndFinalize` - Reviews and finalizes the proposal

### Controllers

- `RfpsController` - Handles RFP uploads and starts the graph processing
- `LanggraphRunsController` - Provides status information for graph runs

### Models

- `Attachment` - Stores RFP documents
- `LanggraphRun` - Stores graph execution state and metadata

## Using the Application

### Starting a New Proposal Draft

To start a new proposal draft process, send a POST request to `/rfps` with a file parameter:

```bash
curl -X POST -F "file=@spec/fixtures/rfp.txt" http://localhost:3000/rfps
```

This will:
1. Create an `Attachment` record for the RFP
2. Start a new `ProposalDraftGraph` run
3. Queue a background job to process the graph
4. Return the run ID and status

### Checking Run Status

To check the status of a run, send a GET request to `/langgraph_runs/:id`:

```bash
curl http://localhost:3000/langgraph_runs/1.json
```

## LangSmith Tracing (Optional)

To enable LangSmith tracing:

1. Set the following environment variables:

```bash
export LANGSMITH_API_KEY=your_api_key
export LANGSMITH_PROJECT=langgraph-rails-example
```

2. Restart the server and worker

## Generators Used

This example app was created using the following generators:

```bash
rails generate langgraphrb_rails:install
rails generate langgraphrb_rails:persistence
rails generate langgraphrb_rails:jobs
rails generate langgraphrb_rails:graph proposal_draft parse_rfp generate_proposal review_and_finalize
rails generate langgraphrb_rails:tracing
```

```ruby
class ChatGraph
  include LangGraphRB::Graph
  
  # Define your nodes
  def self.define_nodes
    {
      generate_response: ->(state, context) {
        # In a real application, you would call an LLM API here
        response = "This is a response to: #{state[:input]}"
        
        # Return updated state
        state.merge(response: response)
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
      thread_id: thread_id
    }
  end
  
  # Stream the graph execution
  def self.stream(input, options = {})
    # Create initial state
    state = { input: input }
    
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
```

3. Generate a controller for chat:

```bash
rails generate langgraph_rb:controller chats index create show
```

4. Create a model for state persistence:

```bash
rails generate langgraph_rb:model graph_state thread_id:string state:json
rails db:migrate
```

5. Update your configuration in `config/langgraph_rb.yml`:

```yaml
default: &default
  store_adapter: memory
  store_options: {}
  observers: []

development:
  <<: *default
  store_adapter: active_record
  store_options:
    model: GraphState
    ttl: 86400 # 24 hours

test:
  <<: *default

production:
  <<: *default
  store_adapter: redis
  store_options:
    url: <%= ENV.fetch("REDIS_URL") { "redis://localhost:6379/0" } %>
    ttl: 604800 # 1 week
```

6. Start your Rails server:

```bash
rails server
```

7. Visit http://localhost:3000/chats to interact with your chat application!

## Using Background Jobs

1. Generate a job for processing chat messages:

```bash
rails generate langgraph_rb:job chat_processor
```

2. Update the job to process messages asynchronously:

```ruby
# app/jobs/chat_processor_job.rb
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
    
    # Update the database or perform other actions with the result
    # For example:
    ChatMessage.create(
      thread_id: result[:thread_id],
      content: result[:response],
      role: 'assistant'
    )
    
    # Return the result
    result
  end
end
```

3. Enqueue the job from your controller:

```ruby
# app/controllers/chats_controller.rb
def create
  # Save the user message
  @message = ChatMessage.create(
    content: params[:message],
    role: 'user',
    thread_id: params[:thread_id] || SecureRandom.hex(8)
  )
  
  # Process asynchronously
  ChatProcessorJob.perform_later(
    params[:message],
    thread_id: @message.thread_id
  )
  
  respond_to do |format|
    format.html { redirect_to chat_path(@message.thread_id) }
    format.json { render json: { status: 'processing', thread_id: @message.thread_id } }
  end
end
```

## Using Rake Tasks

1. Generate a task for batch processing:

```bash
rails generate langgraph_rb:task chat_processor
```

2. Run the task to process pending messages:

```bash
rails langgraph_rb:chat_processor:process
```

## Additional Resources

For more information, refer to:
- [LangGraphRB Rails Documentation](https://github.com/cdaviis/langgraphrb_rails)
- [LangGraphRB Documentation](https://github.com/fulit103/langgraph_rb)

## Compatibility Notes

### Rails Version Compatibility

This example app is configured to work best with Rails 7.0.x. There are known compatibility issues with Rails 7.1.x and Rails 8.x as described in the main gem's README.

### Local Development Setup

If you're developing the gem locally and want to test with this example app, you'll need to have the following repositories cloned at the same directory level:

```
/your/path/
  ├── langgraph_rb/
  ├── langgraphrb_rails/
  │    └── examples/sample_app/
  └── langsmithrb_rails/
```

Then uncomment the local path lines in the Gemfile.
