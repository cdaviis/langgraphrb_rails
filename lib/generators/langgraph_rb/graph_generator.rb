require 'rails/generators/base'
require_relative 'compatibility'

module LanggraphRb
  module Generators
    class GraphGenerator < Rails::Generators::NamedBase
      include LanggraphRb::Generators::Compatibility
      source_root File.expand_path('graph/templates', __dir__)
      
      desc "Creates a new LangGraphRB graph in app/graphs"
      
      def create_graph_file
        template "graph.rb", File.join("app/graphs", "#{file_name}_graph.rb")
      end
      
      private
      
      def graph_class_name
        "#{class_name}Graph"
      end
    end
  end
end
