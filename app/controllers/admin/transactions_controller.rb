class Admin::TransactionsController < ApplicationController
  def index
    @pagy, @transactions = pagy(Transaction.includes(:user).order(created_at: :desc), items: 25)

    @total_deposits = Transaction.where(transaction_type: "deposit", status: "completed").sum(:amount)
    @total_withdrawals = Transaction.where(transaction_type: "withdraw", status: "completed").sum(:amount)
    @pending_count = Transaction.where(status: "pending").count
  end
end
