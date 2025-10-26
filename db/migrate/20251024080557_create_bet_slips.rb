class CreateBetSlips < ActiveRecord::Migration[8.1]
  def change
    create_table :bet_slips do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status, default: "active"
      t.decimal :total_odds, precision: 10, scale: 2, default: 1.0
      t.decimal :total_stake, precision: 10, scale: 2, default: 0.0
      t.decimal :potential_payout, precision: 10, scale: 2, default: 0.0
      t.string :bet_type, default: "single"

      t.timestamps
    end

    add_index :bet_slips, :status
    add_index :bet_slips, [ :user_id, :status ]
  end
end
