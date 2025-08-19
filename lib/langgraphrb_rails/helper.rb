module LanggraphrbRails
  module Helper
    # Helper method to render a chat interface for a LangGraphRB graph
    def langgraph_chat_interface(options = {})
      graph_class = options[:graph_class]
      container_id = options[:container_id] || 'langgraph-chat'
      placeholder = options[:placeholder] || 'Type your message here...'
      submit_text = options[:submit_text] || 'Send'
      submit_path = options[:submit_path] || url_for(controller: controller_name, action: 'create')
      css_class = ['langgraph-chat-container', options[:css_class]].compact.join(' ')
      
      content_tag :div, class: css_class, id: container_id do
        messages_div = content_tag(:div, class: 'langgraph-messages', id: "#{container_id}-messages") do
          # Render existing messages if provided
          if options[:messages].present?
            safe_join(options[:messages].map do |message|
              content_tag(:div, class: "langgraph-message #{message[:role]}") do
                content_tag(:p, message[:content])
              end
            end)
          else
            ""
          end
        end
        
        form = form_with(url: submit_path, class: 'langgraph-chat-form', id: "#{container_id}-form", data: { turbo: false }) do |f|
          f.text_area(:message, class: 'langgraph-chat-input', placeholder: placeholder) +
          f.submit(submit_text, class: 'langgraph-chat-submit')
        end
        
        messages_div + form
      end
    end
    
    # Helper method to render a streaming chat interface
    def langgraph_streaming_chat_interface(options = {})
      container_id = options[:container_id] || 'langgraph-streaming-chat'
      placeholder = options[:placeholder] || 'Type your message here...'
      submit_text = options[:submit_text] || 'Send'
      stream_path = options[:stream_path] || url_for(controller: controller_name, action: 'stream')
      css_class = ['langgraph-chat-container', options[:css_class]].compact.join(' ')
      
      content_tag :div, class: css_class, id: container_id do
        messages_div = content_tag(:div, class: 'langgraph-messages', id: "#{container_id}-messages") do
          # Render existing messages if provided
          if options[:messages].present?
            safe_join(options[:messages].map do |message|
              content_tag(:div, class: "langgraph-message #{message[:role]}") do
                content_tag(:p, message[:content])
              end
            end)
          else
            ""
          end
        end
        
        form = form_with(url: stream_path, method: :post, class: 'langgraph-chat-form', id: "#{container_id}-form", data: { turbo: false }) do |f|
          f.text_area(:message, class: 'langgraph-chat-input', placeholder: placeholder) +
          f.submit(submit_text, class: 'langgraph-chat-submit') +
          content_tag(:div, '', class: 'langgraph-typing-indicator', id: "#{container_id}-typing")
        end
        
        # Add JavaScript for streaming
        js_code = javascript_tag do
          <<-JS.html_safe
            document.addEventListener('DOMContentLoaded', function() {
              const form = document.getElementById('#{container_id}-form');
              const messagesContainer = document.getElementById('#{container_id}-messages');
              const typingIndicator = document.getElementById('#{container_id}-typing');
              
              form.addEventListener('submit', function(e) {
                e.preventDefault();
                
                const messageInput = form.querySelector('textarea[name="message"]');
                const userMessage = messageInput.value.trim();
                
                if (!userMessage) return;
                
                // Add user message to the UI
                const userDiv = document.createElement('div');
                userDiv.className = 'langgraph-message user';
                userDiv.innerHTML = '<p>' + userMessage.replace(/</g, '&lt;').replace(/>/g, '&gt;') + '</p>';
                messagesContainer.appendChild(userDiv);
                
                // Show typing indicator
                typingIndicator.style.display = 'block';
                
                // Clear the input
                messageInput.value = '';
                
                // Scroll to bottom
                messagesContainer.scrollTop = messagesContainer.scrollHeight;
                
                // Start the EventSource connection
                const eventSource = new EventSource(`#{stream_path}?message=${encodeURIComponent(userMessage)}`);
                
                // Create a div for the assistant's response
                const assistantDiv = document.createElement('div');
                assistantDiv.className = 'langgraph-message assistant';
                const assistantP = document.createElement('p');
                assistantDiv.appendChild(assistantP);
                messagesContainer.appendChild(assistantDiv);
                
                // Handle incoming messages
                eventSource.onmessage = function(event) {
                  try {
                    const data = JSON.parse(event.data);
                    
                    // Hide typing indicator when complete
                    if (data.completed) {
                      typingIndicator.style.display = 'none';
                      eventSource.close();
                    }
                    
                    // Update the assistant's message if there's a response
                    if (data.state && data.state.response) {
                      assistantP.textContent = data.state.response;
                      messagesContainer.scrollTop = messagesContainer.scrollHeight;
                    }
                  } catch (e) {
                    console.error('Error parsing event data:', e);
                    typingIndicator.style.display = 'none';
                    eventSource.close();
                  }
                };
                
                // Handle errors
                eventSource.onerror = function() {
                  typingIndicator.style.display = 'none';
                  eventSource.close();
                };
              });
            });
          JS
        end
        
        messages_div + form + js_code
      end
    end
  end
end
