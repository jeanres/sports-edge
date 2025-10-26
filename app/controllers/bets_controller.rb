class BetsController < ApplicationController
  def index
    @user = User.first
    bets = @user.bets.includes(odd: { market: :event })

    bets = filter_by_status(bets)
    bets = filter_by_date_range(bets)
    bets = filter_by_sport(bets)

    @pagy, @bets = pagy(bets.order(created_at: :desc), items: 20)

    @stats = calculate_stats(@user)
  end

  private

  def filter_by_status(bets)
    return bets unless params[:status].present?
    bets.where(status: params[:status])
  end

  def filter_by_date_range(bets)
    case params[:period]
    when "today"
      bets.where("bets.created_at >= ?", Time.current.beginning_of_day)
    when "week"
      bets.where("bets.created_at >= ?", Time.current.beginning_of_week)
    when "month"
      bets.where("bets.created_at >= ?", Time.current.beginning_of_month)
    when "custom"
      if params[:start_date].present? && params[:end_date].present?
        bets.where(created_at: params[:start_date]..params[:end_date])
      else
        bets
      end
    else
      bets
    end
  end

  def filter_by_sport(bets)
    return bets unless params[:sport].present?
    bets.joins(odd: { market: :event }).where(events: { sport: params[:sport] })
  end

  def calculate_stats(user)
    period = params[:period] || "all"
    base_bets = user.bets

    filtered_bets = case period
    when "today"
      base_bets.where("created_at >= ?", Time.current.beginning_of_day)
    when "week"
      base_bets.where("created_at >= ?", Time.current.beginning_of_week)
    when "month"
      base_bets.where("created_at >= ?", Time.current.beginning_of_month)
    else
      base_bets
    end

    {
      total_bets: filtered_bets.count,
      total_wagered: filtered_bets.sum(:amount),
      total_won: filtered_bets.won.count,
      total_lost: filtered_bets.lost.count,
      total_pending: filtered_bets.pending.count,
      total_payouts: filtered_bets.won.sum(:payout),
      net_profit: filtered_bets.won.sum(:payout) - filtered_bets.settled.sum(:amount),
      win_rate: filtered_bets.settled.count > 0 ? (filtered_bets.won.count.to_f / filtered_bets.settled.count * 100).round(2) : 0
    }
  end
end
