class AddApiKeyToFeeds < ActiveRecord::Migration[8.1]
  def change
    add_column :feeds, :api_key, :string
  end
end
