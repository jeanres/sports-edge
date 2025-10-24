class Admin::DashboardController < ApplicationController
  def index
    @total_users = User.count
    @total_events = Event.count
    @live_events_count = Event.live.count
    @upcoming_events_count = Event.upcoming.count
    @finished_events_count = Event.finished.count

    @total_bets = Bet.count
    @pending_bets = Bet.pending.count
    @won_bets = Bet.won.count
    @lost_bets = Bet.lost.count

    @total_wagered = Bet.sum(:amount)
    @total_payouts = Bet.where(status: "won").sum(:payout)
    @total_profit = @total_wagered - @total_payouts

    @recent_bets = Bet.includes(odd: { market: :event }, user: []).order(created_at: :desc).limit(10)
    @top_winners = Bet.where(status: "won").order(payout: :desc).limit(5)
  end
end
