require 'rails_helper'
require 'langgraphrb_rails/helper'

RSpec.describe LanggraphrbRails::Helper do
  # Create a test class that includes the helper
  let(:helper_class) do
    Class.new do
      include LanggraphrbRails::Helper
      
      # Mock ActionView::Helpers methods
      def content_tag(name, content = nil, options = nil, &block)
        options ||= {}
        attrs = options.map { |k, v| "#{k}=\"#{v}\"" }.join(' ')
        "<#{name} #{attrs}>#{content}</#{name}>"
      end
      
      def tag(name, options = nil)
        options ||= {}
        attrs = options.map { |k, v| "#{k}=\"#{v}\"" }.join(' ')
        "<#{name} #{attrs}>"
      end
      
      def javascript_include_tag(source, options = {})
        "<script src=\"#{source}\" #{options.map { |k, v| "#{k}=\"#{v}\"" }.join(' ')}></script>"
      end
      
      def stylesheet_link_tag(source, options = {})
        "<link rel=\"stylesheet\" href=\"#{source}\" #{options.map { |k, v| "#{k}=\"#{v}\"" }.join(' ')}>"
      end
      
      def escape_html(text)
        text.to_s.gsub(/[&<>"']/) { |special| "&##{special.ord};" }
      end
      
      def raw(text)
        text
      end
    end
  end
  
  let(:helper) { helper_class.new }
  
  describe '#langgraph_chat_interface' do
    it 'renders a chat interface with default options' do
      result = helper.langgraph_chat_interface
      
      expect(result).to include('class="langgraph-chat-container"')
      expect(result).to include('class="langgraph-chat-messages"')
      expect(result).to include('class="langgraph-chat-input-form"')
      expect(result).to include('placeholder="Type your message..."')
      expect(result).to include('value="Send"')
    end
    
    it 'allows customizing container ID' do
      result = helper.langgraph_chat_interface(container_id: 'custom-chat')
      expect(result).to include('id="custom-chat"')
    end
    
    it 'allows customizing placeholder text' do
      result = helper.langgraph_chat_interface(placeholder: 'Enter message')
      expect(result).to include('placeholder="Enter message"')
    end
    
    it 'allows customizing submit text' do
      result = helper.langgraph_chat_interface(submit_text: 'Submit')
      expect(result).to include('value="Submit"')
    end
    
    it 'allows adding custom CSS classes' do
      result = helper.langgraph_chat_interface(css_class: 'custom-class')
      expect(result).to include('class="langgraph-chat-container custom-class"')
    end
  end
  
  describe '#langgraph_streaming_chat_interface' do
    it 'renders a streaming chat interface with default options' do
      result = helper.langgraph_streaming_chat_interface
      
      expect(result).to include('class="langgraph-streaming-chat-container"')
      expect(result).to include('class="langgraph-chat-messages"')
      expect(result).to include('class="langgraph-chat-input-form"')
      expect(result).to include('data-stream-path="/langgraph_rb/stream"')
    end
    
    it 'allows customizing stream path' do
      result = helper.langgraph_streaming_chat_interface(stream_path: '/custom/stream')
      expect(result).to include('data-stream-path="/custom/stream"')
    end
    
    it 'includes event handlers for streaming' do
      result = helper.langgraph_streaming_chat_interface
      expect(result).to include('addEventListener')
      expect(result).to include('new EventSource')
    end
  end
  
  describe '#format_message' do
    it 'formats plain text messages' do
      result = helper.format_message('Hello, world!')
      expect(result).to eq('Hello, world!')
    end
    
    it 'escapes HTML by default' do
      result = helper.format_message('<script>alert("XSS")</script>')
      expect(result).not_to include('<script>')
    end
    
    it 'renders markdown when enabled' do
      result = helper.format_message('**Bold text**', markdown: true)
      expect(result).to include('<strong>Bold text</strong>')
    end
    
    it 'allows HTML when explicitly enabled' do
      result = helper.format_message('<em>Emphasized</em>', html_safe: true)
      expect(result).to include('<em>Emphasized</em>')
    end
  end
  
  describe '#render_message' do
    it 'renders a user message' do
      result = helper.render_message('Hello', role: 'user')
      expect(result).to include('class="langgraph-message user-message"')
      expect(result).to include('Hello')
    end
    
    it 'renders an assistant message' do
      result = helper.render_message('Hello', role: 'assistant')
      expect(result).to include('class="langgraph-message assistant-message"')
      expect(result).to include('Hello')
    end
    
    it 'allows custom CSS classes' do
      result = helper.render_message('Hello', role: 'user', css_class: 'custom')
      expect(result).to include('class="langgraph-message user-message custom"')
    end
  end
end
