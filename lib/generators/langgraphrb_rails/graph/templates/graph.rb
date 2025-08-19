# frozen_string_literal: true

class <%= class_name %>Graph
  include LangGraphRB::Graph
  
  # Define nodes and edges
<% if options[:nodes].present? %>
  <%= node_connections.join("\n  ") %>
<% else %>
  node :start, to: :process
  node :process, to: :finish
  node :finish, terminal: true
<% end %>
end
