class CreateLanggraphRuns < ActiveRecord::Migration[<%= ActiveRecord::Migration.current_version %>]
  def change
    create_table :langgraph_runs do |t|
      t.string :thread_id, null: false, index: true
      t.string :graph, null: false
      t.string :current_node
      t.integer :status, default: 0, null: false
      t.jsonb :state, default: {}
      t.jsonb :context, default: {}
      t.text :error
      t.datetime :expires_at
      t.timestamps
    end
    
    add_index :langgraph_runs, :status
    add_index :langgraph_runs, :expires_at
  end
end
