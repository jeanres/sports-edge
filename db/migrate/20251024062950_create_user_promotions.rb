class CreateUserPromotions < ActiveRecord::Migration[8.1]
  def change
    create_table :user_promotions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :promotion, null: false, foreign_key: true
      t.datetime :claimed_at
      t.decimal :deposit_amount
      t.decimal :bonus_received
      t.string :status

      t.timestamps
    end
  end
end
