module LanggraphrbRails
  module Stores
    class ActiveRecordStore
      def initialize(options = {})
        @model = options[:model] || raise(ArgumentError, "Model class is required")
        @ttl = options[:ttl] # Optional TTL for cleanup
      end

      def get(thread_id)
        record = @model.find_by(thread_id: thread_id)
        return nil unless record
        
        record.state
      end

      def put(thread_id, data)
        record = @model.find_or_initialize_by(thread_id: thread_id)
        record.state = data
        record.save!
        
        # Set expiration if TTL is provided
        if @ttl && defined?(Rails.cache)
          Rails.cache.write("#{@model.name.underscore}:#{thread_id}:expiry", true, expires_in: @ttl)
        end
        
        data
      end

      def delete(thread_id)
        record = @model.find_by(thread_id: thread_id)
        record&.destroy
      end

      def exists?(thread_id)
        @model.exists?(thread_id: thread_id)
      end
      
      # Cleanup expired records (can be called from a background job)
      def cleanup_expired
        return unless @ttl && defined?(Rails.cache)
        
        @model.find_each do |record|
          # Handle both String and Class names
          model_name = @model.name.is_a?(String) ? @model.name.downcase : @model.name.underscore
          cache_key = "#{model_name}:#{record.thread_id}:expiry"
          record.destroy unless Rails.cache.exist?(cache_key)
        end
      end
    end
  end
end
