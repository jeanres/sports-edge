class AddResponsibleGamblingLimitsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :daily_bet_limit, :decimal
    add_column :users, :weekly_bet_limit, :decimal
    add_column :users, :monthly_bet_limit, :decimal
    add_column :users, :daily_loss_limit, :decimal
    add_column :users, :weekly_loss_limit, :decimal
    add_column :users, :monthly_loss_limit, :decimal
    add_column :users, :session_time_limit, :integer
    add_column :users, :last_session_start, :datetime
  end
end
