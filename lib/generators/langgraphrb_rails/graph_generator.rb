require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphrbRails
  module Generators
    class GraphGenerator < Rails::Generators::NamedBase
      include LanggraphrbRails::Generators::Compatibility
      source_root File.expand_path('templates', __dir__)
      
      class_option :nodes, type: :string, desc: "Comma-separated list of node names to create"
      
      desc "Creates a new LanggraphRB graph and associated nodes"
      
      def create_graph_file
        template "graph.rb", "app/langgraphs/#{file_name}_graph.rb"
      end
      
      def create_node_files
        return unless options[:nodes].present?
        
        nodes = options[:nodes].split(',').map(&:strip)
        nodes.each do |node_name|
          @node_name = node_name
          template "node.rb", "app/langgraphs/nodes/#{node_name}.rb"
        end
      end
      
      private
      
      def node_class_name(node_name)
        node_name.camelize
      end
      
      def node_connections
        return [] unless options[:nodes].present?
        
        nodes = options[:nodes].split(',').map(&:strip)
        nodes.map.with_index do |node, index|
          if index == nodes.length - 1
            "node :#{node}, terminal: true"
          else
            "node :#{node}, to: :#{nodes[index + 1]}"
          end
        end
      end
    end
  end
end
