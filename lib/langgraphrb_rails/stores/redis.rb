require 'redis'
require 'json'

module LanggraphrbRails
  module Stores
    class RedisStore
      # Add namespace accessor
      attr_reader :namespace
      
      # Class method to create a new store
      def self.create(options = {})
        new(options)
      end
      
      def initialize(options = {})
        @redis = options[:client] || Redis.new(url: options[:url] || ENV['REDIS_URL'] || 'redis://localhost:6379/0')
        @namespace = options[:namespace] || 'langgraph_rb'
        @ttl = options[:ttl] || 86400 # 24 hours default TTL
      end

      def get(thread_id)
        key = namespaced_key(thread_id)
        data = @redis.get(key)
        return nil unless data
        
        JSON.parse(data)
      end

      def put(thread_id, data, ttl = nil)
        key = namespaced_key(thread_id)
        if ttl
          @redis.set(key, JSON.generate(data), ex: ttl)
        else
          @redis.set(key, JSON.generate(data))
          @redis.expire(key, @ttl) if @ttl
        end
        data
      end

      def delete(thread_id)
        key = namespaced_key(thread_id)
        @redis.del(key)
      end

      def exists?(thread_id)
        key = namespaced_key(thread_id)
        @redis.exists?(key)
      end

      private

      def namespaced_key(thread_id)
        "#{@namespace}:#{thread_id}"
      end
    end
  end
end
