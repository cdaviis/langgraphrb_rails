class CreateAttachments < ActiveRecord::Migration[7.1]
  def change
    create_table :attachments do |t|
      t.string :kind, null: false
      t.string :file, null: false
      t.integer :uploaded_by_id

      t.timestamps
    end
    
    add_index :attachments, :kind
    add_index :attachments, :uploaded_by_id
  end
end
