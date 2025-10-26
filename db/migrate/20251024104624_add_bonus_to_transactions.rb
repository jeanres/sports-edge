class AddBonusToTransactions < ActiveRecord::Migration[8.1]
  def change
    add_column :transactions, :bonus, :boolean, default: false, null: false
  end
end
