class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :transaction_type, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :status, default: 'pending', null: false
      t.string :reference_number
      t.text :notes

      t.timestamps
    end

    add_index :transactions, :transaction_type
    add_index :transactions, :status
  end
end
