class Admin::BetsController < ApplicationController
  def index
    @bets = Bet.includes(odd: { market: :event }, user: []).order(created_at: :desc).limit(100)
    @total_bets = Bet.count
    @pending_bets = Bet.pending.count
    @won_bets = Bet.won.count
    @lost_bets = Bet.lost.count
    @total_wagered = Bet.sum(:amount)
    @total_payouts = Bet.where(status: "won").sum(:payout)
  end
end
