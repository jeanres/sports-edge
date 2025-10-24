class CreateBets < ActiveRecord::Migration[8.1]
  def change
    create_table :bets do |t|
      t.references :user, null: false, foreign_key: true
      t.references :odd, null: false, foreign_key: true
      t.decimal :amount
      t.string :status
      t.decimal :payout

      t.timestamps
    end
  end
end
