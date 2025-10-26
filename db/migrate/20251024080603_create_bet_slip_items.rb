class CreateBetSlipItems < ActiveRecord::Migration[8.1]
  def change
    create_table :bet_slip_items do |t|
      t.references :bet_slip, null: false, foreign_key: true
      t.references :odd, null: false, foreign_key: true
      t.decimal :stake, precision: 10, scale: 2, default: 0.0
      t.decimal :odd_value, precision: 10, scale: 2

      t.timestamps
    end

    add_index :bet_slip_items, [ :bet_slip_id, :odd_id ], unique: true
  end
end
