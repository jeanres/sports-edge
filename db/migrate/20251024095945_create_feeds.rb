class CreateFeeds < ActiveRecord::Migration[8.1]
  def change
    create_table :feeds do |t|
      t.string :name, null: false
      t.string :api_url, null: false
      t.json :headers
      t.json :field_mappings
      t.boolean :active, default: true
      t.datetime :last_synced_at
      t.integer :sync_frequency, default: 300

      t.timestamps
    end
  end
end
