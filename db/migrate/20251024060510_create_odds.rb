class CreateOdds < ActiveRecord::Migration[8.1]
  def change
    create_table :odds do |t|
      t.references :market, null: false, foreign_key: true
      t.string :name
      t.decimal :value
      t.string :status

      t.timestamps
    end
  end
end
