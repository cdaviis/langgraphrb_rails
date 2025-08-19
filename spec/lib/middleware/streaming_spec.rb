require 'rails_helper'
require 'langgraphrb_rails/middleware/streaming'

RSpec.describe LanggraphrbRails::Middleware::Streaming do
  let(:app) { double('app') }
  let(:middleware) { described_class.new(app) }
  
  describe '#call' do
    context 'when path does not match stream path' do
      it 'passes the request to the app' do
        env = { 'PATH_INFO' => '/some/other/path' }
        
        expect(app).to receive(:call).with(env).and_return([200, {}, ['OK']])
        
        status, headers, body = middleware.call(env)
        expect(status).to eq(200)
        expect(body).to eq(['OK'])
      end
    end
    
    context 'when path matches stream path' do
      let(:env) { { 'PATH_INFO' => '/langgraph_rb/stream', 'rack.input' => StringIO.new } }
      
      context 'with missing parameters' do
        it 'returns a 400 error when graph_class is missing' do
          request = double('request', params: { 'input' => 'test' })
          allow(Rack::Request).to receive(:new).and_return(request)
          
          status, headers, body = middleware.call(env)
          
          expect(status).to eq(400)
          expect(headers['Content-Type']).to eq('text/plain')
          expect(body).to eq(['Missing required parameter: graph_class'])
        end
        
        it 'returns a 400 error when input is missing' do
          request = double('request', params: { 'graph_class' => 'TestGraph' })
          allow(Rack::Request).to receive(:new).and_return(request)
          
          status, headers, body = middleware.call(env)
          
          expect(status).to eq(400)
          expect(headers['Content-Type']).to eq('text/plain')
          expect(body).to eq(['Missing required parameter: input'])
        end
      end
      
      context 'with non-existent graph class' do
        it 'returns a 404 error' do
          request = double('request', params: { 'graph_class' => 'NonExistentGraph', 'input' => 'test' })
          allow(Rack::Request).to receive(:new).and_return(request)
          
          status, headers, body = middleware.call(env)
          
          expect(status).to eq(404)
          expect(headers['Content-Type']).to eq('text/plain')
          expect(body).to eq(['Graph class not found'])
        end
      end
      
      context 'with valid graph class' do
        before do
          # Define a test graph class
          module LanggraphrbRails
            module Middleware
              class TestGraph
                def self.stream(input, options = {}, &block)
                  yield({ step: 1, output: 'First step' })
                  yield({ step: 2, output: 'Second step', completed: true })
                end
              end
            end
          end
        end
        
        it 'streams the graph execution' do
          request = double('request', params: { 
            'graph_class' => 'LanggraphrbRails::Middleware::TestGraph', 
            'input' => 'test' 
          })
          allow(Rack::Request).to receive(:new).and_return(request)
          
          # Mock the response object
          response = double('response')
          expect(response).to receive(:write).with(/data: .*First step.*/).ordered
          expect(response).to receive(:write).with(/data: .*Second step.*/).ordered
          expect(response).to receive(:close).ordered
          
          env['rack.hijack'] = proc {}
          env['rack.hijack_io'] = response
          
          status, headers, body = middleware.call(env)
          
          expect(status).to eq(200)
          expect(headers['Content-Type']).to eq('text/event-stream')
          expect(headers['Cache-Control']).to eq('no-cache')
          expect(headers['Connection']).to eq('keep-alive')
        end
      end
      
      context 'with graph class that does not support streaming' do
        before do
          # Define a test graph class without stream method
          module LanggraphrbRails
            module Middleware
              class NonStreamingGraph
                def self.invoke(input, options = {})
                  { response: 'Test response' }
                end
              end
            end
          end
        end
        
        it 'returns a 400 error' do
          request = double('request', params: { 
            'graph_class' => 'LanggraphrbRails::Middleware::NonStreamingGraph', 
            'input' => 'test' 
          })
          allow(Rack::Request).to receive(:new).and_return(request)
          
          status, headers, body = middleware.call(env)
          
          expect(status).to eq(400)
          expect(headers['Content-Type']).to eq('text/plain')
          expect(body).to eq(['Graph class does not support streaming'])
        end
      end
      
      context 'when an error occurs during streaming' do
        before do
          # Define a test graph class that raises an error
          module LanggraphrbRails
            module Middleware
              class ErrorGraph
                def self.stream(input, options = {}, &block)
                  raise 'Test error'
                end
              end
            end
          end
        end
        
        it 'returns a 500 error' do
          request = double('request', params: { 
            'graph_class' => 'LanggraphrbRails::Middleware::ErrorGraph', 
            'input' => 'test' 
          })
          allow(Rack::Request).to receive(:new).and_return(request)
          
          status, headers, body = middleware.call(env)
          
          expect(status).to eq(500)
          expect(headers['Content-Type']).to eq('text/plain')
          expect(body.first).to match(/Error during streaming/)
        end
      end
    end
  end
  
  describe '.stream_path' do
    it 'returns the default stream path' do
      expect(described_class.stream_path).to eq('/langgraph_rb/stream')
    end
    
    it 'allows setting a custom stream path' do
      original_path = described_class.stream_path
      
      described_class.stream_path = '/custom/stream/path'
      expect(described_class.stream_path).to eq('/custom/stream/path')
      
      # Reset to original value
      described_class.stream_path = original_path
    end
  end
end
