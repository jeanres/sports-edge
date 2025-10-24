class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :sport
      t.string :home_team
      t.string :away_team
      t.datetime :start_time
      t.string :status
      t.integer :home_score
      t.integer :away_score

      t.timestamps
    end
  end
end
