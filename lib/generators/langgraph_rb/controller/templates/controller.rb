class <%= class_name %>Controller < ApplicationController
  # GET /<%= file_name %>
  def index
    # You can render a view with a form to interact with the graph
  end

  # POST /<%= file_name %>
  def create
    # Process the input with the graph
    result = <%= graph_class_name %>.invoke(input: params[:message])
    
    respond_to do |format|
      format.html { redirect_to <%= singular_table_name %>_path(id: result[:thread_id]), notice: "Processing complete" }
      format.json { render json: { response: result[:response], thread_id: result[:thread_id] } }
    end
  end

  # GET /<%= file_name %>/stream
  def stream
    response.headers['Content-Type'] = 'text/event-stream'
    response.headers['Last-Modified'] = Time.now.httpdate
    
    <%= graph_class_name %>.stream(input: params[:message]) do |step_result|
      response.stream.write("data: #{step_result.to_json}\n\n")
      
      if step_result[:completed]
        response.stream.close
      end
    end
  rescue ActionController::Live::ClientDisconnected
    response.stream.close
  end

  # GET /<%= file_name %>/:id
  def show
    # Retrieve the thread state if needed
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
        format.html { redirect_to <%= plural_table_name %>_path, alert: "Thread not found" }
        format.json { render json: { error: "Thread not found" }, status: :not_found }
      end
    end
  end
end
