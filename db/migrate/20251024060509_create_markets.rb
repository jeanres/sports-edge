class CreateMarkets < ActiveRecord::Migration[8.1]
  def change
    create_table :markets do |t|
      t.references :event, null: false, foreign_key: true
      t.string :name
      t.string :market_type

      t.timestamps
    end
  end
end
