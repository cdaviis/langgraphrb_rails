require "test_helper"
require "langgraphrb_rails/helper"

module LanggraphrbRails
  class HelperTest < ActionView::TestCase
    include LanggraphrbRails::Helper
    
    # Basic Chat Interface Tests
    test "langgraph_chat_interface generates chat container" do
      html = langgraph_chat_interface
      assert_match /langgraph-chat-container/, html
      assert_match /langgraph-messages/, html
      assert_match /langgraph-chat-form/, html
      assert_match /langgraph-input/, html
      assert_match /langgraph-submit/, html
      assert_match /form action="\/langgraph_rb\/chat"/, html
    end
    
    test "langgraph_chat_interface accepts custom options" do
      html = langgraph_chat_interface(
        container_id: 'custom-chat',
        placeholder: 'Custom placeholder',
        submit_text: 'Custom submit',
        form_action: '/custom/path',
        form_method: 'GET',
        input_name: 'custom_input',
        thread_id: '12345'
      )
      
      assert_match /id="custom-chat"/, html
      assert_match /placeholder="Custom placeholder"/, html
      assert_match />Custom submit</, html
      assert_match /form action="\/custom\/path"/, html
      assert_match /method="GET"/, html
      assert_match /name="custom_input"/, html
      assert_match /name="thread_id" value="12345"/, html
    end
    
    test "langgraph_chat_interface renders existing messages" do
      messages = [
        { role: 'user', content: 'Hello' },
        { role: 'assistant', content: 'Hi there!' },
        { role: 'system', content: 'System message' }
      ]
      
      html = langgraph_chat_interface(messages: messages)
      
      assert_match /langgraph-message user/, html
      assert_match />Hello</, html
      assert_match /langgraph-message assistant/, html
      assert_match />Hi there!</, html
      assert_match /langgraph-message system/, html
      assert_match />System message</, html
    end
    
    test "langgraph_chat_interface handles message formatting" do
      messages = [
        { role: 'user', content: "Hello\nHow are you?" },
        { role: 'assistant', content: "I'm *fine* thank you!" }
      ]
      
      html = langgraph_chat_interface(messages: messages)
      
      assert_match /Hello<br \/>How are you\?/, html
      assert_match /I'm <em>fine<\/em> thank you!/, html
    end
    
    test "langgraph_chat_interface with custom CSS classes" do
      html = langgraph_chat_interface(
        container_class: 'custom-container',
        messages_class: 'custom-messages',
        form_class: 'custom-form',
        input_class: 'custom-input',
        submit_class: 'custom-submit'
      )
      
      assert_match /class="langgraph-chat-container custom-container"/, html
      assert_match /class="langgraph-messages custom-messages"/, html
      assert_match /class="langgraph-chat-form custom-form"/, html
      assert_match /class="langgraph-input custom-input"/, html
      assert_match /class="langgraph-submit custom-submit"/, html
    end
    
    # Streaming Chat Interface Tests
    test "langgraph_streaming_chat_interface generates streaming chat container" do
      html = langgraph_streaming_chat_interface
      
      assert_match /langgraph-chat-container/, html
      assert_match /langgraph-messages/, html
      assert_match /langgraph-chat-form/, html
      assert_match /langgraph-typing-indicator/, html
      assert_match /EventSource/, html
      assert_match /new EventSource/, html
      assert_match /stream_path = '\/langgraph_rb\/stream'/, html
    end
    
    test "langgraph_streaming_chat_interface accepts custom options" do
      html = langgraph_streaming_chat_interface(
        container_id: 'custom-streaming-chat',
        placeholder: 'Custom streaming placeholder',
        submit_text: 'Custom streaming submit',
        stream_path: '/custom/stream',
        thread_id: 'abc123',
        auto_scroll: false
      )
      
      assert_match /id="custom-streaming-chat"/, html
      assert_match /placeholder="Custom streaming placeholder"/, html
      assert_match />Custom streaming submit</, html
      assert_match /stream_path = '\/custom\/stream'/, html
      assert_match /thread_id: 'abc123'/, html
      assert_match /auto_scroll = false/, html
    end
    
    test "langgraph_streaming_chat_interface with custom event handlers" do
      html = langgraph_streaming_chat_interface(
        on_start: 'console.log("Stream started");',
        on_message: 'console.log(data);',
        on_complete: 'console.log("Stream completed");',
        on_error: 'console.error("Stream error");'
      )
      
      assert_match /Stream started/, html
      assert_match /console\.log\(data\)/, html
      assert_match /Stream completed/, html
      assert_match /Stream error/, html
    end
    
    test "langgraph_streaming_chat_interface with custom typing indicator" do
      html = langgraph_streaming_chat_interface(
        typing_indicator_html: '<div class="custom-typing">Thinking...</div>'
      )
      
      assert_match /<div class="custom-typing">Thinking\.\.\.<\/div>/, html
    end
    
    # Helper method tests
    test "format_message_content handles markdown" do
      content = "# Heading\n\nThis is a *test* with [link](https://example.com)"
      formatted = format_message_content(content)
      
      assert_match /<h1>Heading<\/h1>/, formatted
      assert_match /This is a <em>test<\/em> with/, formatted
      assert_match /<a href="https:\/\/example\.com">link<\/a>/, formatted
    end
    
    test "format_message_content escapes HTML" do
      content = "<script>alert('xss');</script>"
      formatted = format_message_content(content)
      
      assert_no_match /<script>/, formatted
      assert_match /&lt;script&gt;/, formatted
    end
    
    test "render_message generates message HTML" do
      message = { role: 'user', content: 'Test message' }
      html = render_message(message)
      
      assert_match /langgraph-message user/, html
      assert_match />Test message</, html
    end
    
    test "render_message with custom timestamp" do
      message = { role: 'assistant', content: 'Test', timestamp: '2023-01-01T12:00:00Z' }
      html = render_message(message)
      
      assert_match /langgraph-message assistant/, html
      assert_match />Test</, html
      assert_match /2023-01-01T12:00:00Z/, html
    end
  end
end
