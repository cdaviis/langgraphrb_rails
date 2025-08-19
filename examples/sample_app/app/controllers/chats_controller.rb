class ChatsController < ApplicationController
  include ActionController::Live
  
  # GET /chats
  def index
    # You can render a view with a form to interact with the graph
    @threads = GraphState.order(updated_at: :desc).limit(10)
  end

  # POST /chats
  def create
    # Process the input with the graph
    result = ChatGraph.invoke(
      params[:message],
      thread_id: params[:thread_id]
    )
    
    respond_to do |format|
      format.html { redirect_to chat_path(result[:thread_id]), notice: "Message processed" }
      format.json { render json: { response: result[:response], thread_id: result[:thread_id] } }
    end
  end

  # GET /chats/stream
  def stream
    response.headers['Content-Type'] = 'text/event-stream'
    response.headers['Last-Modified'] = Time.now.httpdate
    response.headers['Cache-Control'] = 'no-cache'
    response.headers['Connection'] = 'keep-alive'
    
    begin
      ChatGraph.stream(params[:message], thread_id: params[:thread_id]) do |step_result|
        response.stream.write("data: #{step_result.to_json}\n\n")
        
        if step_result[:completed]
          response.stream.close
        end
      end
    rescue ActionController::Live::ClientDisconnected
      logger.info "Client disconnected"
    ensure
      response.stream.close
    end
  end

  # GET /chats/:id
  def show
    # Retrieve the thread state
    thread_id = params[:id]
    store = LanggraphrbRails.create_store
    
    if store.exists?(thread_id)
      @state = store.get(thread_id)
      
      respond_to do |format|
        format.html
        format.json { render json: @state }
      end
    else
      respond_to do |format|
        format.html { redirect_to chats_path, alert: "Chat thread not found" }
        format.json { render json: { error: "Chat thread not found" }, status: :not_found }
      end
    end
  end
end
