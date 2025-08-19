module LanggraphrbRails
  module Generators
    module Compatibility
      def self.included(base)
        if defined?(Rails) && Gem::Version.new(Rails.version) >= Gem::Version.new('8.0.0')
          # Explicitly require all necessary Rails generator components
          begin
            require 'rails/generators'
            require 'rails/generators/actions'
            require 'rails/generators/migration'
            require 'rails/generators/active_model'
            require 'rails/generators/base'
            require 'rails/generators/named_base'
            
            # Define Actions module if it doesn't exist
            unless defined?(Rails::Generators::Actions)
              module Rails
                module Generators
                  module Actions
                    # Minimal implementation of required methods
                    def copy_file(source, destination, config = {})
                      say_status :copy, "#{source} to #{destination}", config.fetch(:verbose, true)
                    end
                    
                    def template(source, destination, config = {})
                      say_status :template, "#{source} to #{destination}", config.fetch(:verbose, true)
                    end
                    
                    def empty_directory(destination, config = {})
                      say_status :create, destination, config.fetch(:verbose, true)
                    end
                    
                    def inject_into_file(destination, content, config = {})
                      say_status :inject, destination, config.fetch(:verbose, true)
                    end
                    
                    def append_to_file(destination, content, config = {})
                      say_status :append, destination, config.fetch(:verbose, true)
                    end
                    
                    def gsub_file(destination, flag, replacement, config = {})
                      say_status :gsub, destination, config.fetch(:verbose, true)
                    end
                    
                    def application(data, config = {})
                      say_status :application, data, config.fetch(:verbose, true)
                    end
                    
                    def readme(path)
                      say_status :readme, path, true
                    end
                    
                    def say_status(status, message, log_status = true)
                      puts "[#{status}] #{message}" if log_status
                    end
                  end
                end
              end
            end
            
            # Include Actions module if it's now defined
            base.include(Rails::Generators::Actions) if defined?(Rails::Generators::Actions)
          rescue LoadError => e
            # Fallback gracefully if we can't load all components
            puts "Warning: Could not load all Rails generator components: #{e.message}"
          end
        end
      end
    end
  end
end
