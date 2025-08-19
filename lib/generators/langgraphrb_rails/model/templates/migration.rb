class Create<%= table_name.camelize %> < ActiveRecord::Migration[<%= ActiveRecord::Migration.current_version %>]
  def change
    create_table :<%= table_name %> do |t|
<% attributes.each do |attribute| -%>
<% if attribute.type == :references -%>
      t.<%= attribute.type %> :<%= attribute.name %><%= attribute.inject_options %>
<% elsif attribute.type == :json || attribute.type == :jsonb -%>
      t.<%= attribute.type %> :<%= attribute.name %>, default: {}<%= attribute.inject_options %>
<% else -%>
      t.<%= attribute.type %> :<%= attribute.name %><%= attribute.inject_options %>
<% end -%>
<% end -%>
      t.timestamps
    end
<% attributes_with_index = attributes.select { |a| a.has_index? || a.reference? } -%>
<% attributes_with_index.each do |attribute| -%>
    add_index :<%= table_name %>, :<%= attribute.index_name %><%= attribute.inject_index_options %>
<% end -%>
  end
end
