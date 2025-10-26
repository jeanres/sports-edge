class AddExternalIdToEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :events, :external_id, :string
    add_index :events, :external_id
  end
end
