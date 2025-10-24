class CreatePromotions < ActiveRecord::Migration[8.1]
  def change
    create_table :promotions do |t|
      t.string :title
      t.text :description
      t.string :promotion_type
      t.decimal :min_deposit
      t.decimal :bonus_amount
      t.integer :bonus_percentage
      t.decimal :max_bonus
      t.boolean :active
      t.datetime :start_date
      t.datetime :end_date

      t.timestamps
    end
  end
end
