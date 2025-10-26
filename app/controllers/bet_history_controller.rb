class BetHistoryController < ApplicationController
  def index
    @user = User.first
    @bets = @user.bets.includes(odd: { market: :event }).order(created_at: :desc)

    filter_by_date_range
    filter_by_sport
    filter_by_status
    filter_by_bet_type

    @pagy, @bets = pagy(@bets, limit: 20)

    calculate_statistics
  end

  def export
    @user = User.first
    @bets = @user.bets.includes(odd: { market: :event }).order(created_at: :desc)

    filter_by_date_range
    filter_by_sport
    filter_by_status
    filter_by_bet_type

    respond_to do |format|
      format.csv do
        headers["Content-Disposition"] = "attachment; filename=\"bet_history_#{Date.current}.csv\""
        headers["Content-Type"] = "text/csv"
        render plain: generate_csv
      end
    end
  end

  private

  def filter_by_date_range
    if params[:start_date].present?
      @bets = @bets.where("bets.created_at >= ?", params[:start_date])
    end

    if params[:end_date].present?
      @bets = @bets.where("bets.created_at <= ?", params[:end_date].to_date.end_of_day)
    end
  end

  def filter_by_sport
    if params[:sport].present? && params[:sport] != "all"
      @bets = @bets.joins(odd: { market: :event }).where(events: { sport: params[:sport] })
    end
  end

  def filter_by_status
    if params[:status].present? && params[:status] != "all"
      @bets = @bets.where(status: params[:status])
    end
  end

  def filter_by_bet_type
    if params[:bet_type].present? && params[:bet_type] != "all"
      @bets = @bets.joins(odd: :market).where(markets: { market_type: params[:bet_type] })
    end
  end

  def calculate_statistics
    all_bets = @user.bets.includes(odd: { market: :event })
    filter_bets_for_stats(all_bets)

    @total_bets = @filtered_stats_bets.count
    @total_wagered = @filtered_stats_bets.sum(:amount)
    @won_bets = @filtered_stats_bets.won.count
    @lost_bets = @filtered_stats_bets.lost.count
    @pending_bets = @filtered_stats_bets.pending.count

    @win_rate = @total_bets > 0 ? (@won_bets.to_f / (@won_bets + @lost_bets) * 100).round(2) : 0
    @total_payout = @filtered_stats_bets.won.sum(:payout)
    @profit_loss = @total_payout - @filtered_stats_bets.settled.sum(:amount)

    @sport_stats = calculate_sport_breakdown
  end

  def filter_bets_for_stats(bets)
    @filtered_stats_bets = bets

    if params[:start_date].present?
      @filtered_stats_bets = @filtered_stats_bets.where("bets.created_at >= ?", params[:start_date])
    end

    if params[:end_date].present?
      @filtered_stats_bets = @filtered_stats_bets.where("bets.created_at <= ?", params[:end_date].to_date.end_of_day)
    end

    if params[:sport].present? && params[:sport] != "all"
      @filtered_stats_bets = @filtered_stats_bets.joins(odd: { market: :event }).where(events: { sport: params[:sport] })
    end

    if params[:status].present? && params[:status] != "all"
      @filtered_stats_bets = @filtered_stats_bets.where(status: params[:status])
    end

    if params[:bet_type].present? && params[:bet_type] != "all"
      @filtered_stats_bets = @filtered_stats_bets.joins(odd: :market).where(markets: { market_type: params[:bet_type] })
    end
  end

  def calculate_sport_breakdown
    sports = @filtered_stats_bets.joins(odd: { market: :event }).distinct.pluck("events.sport")

    sports.map do |sport|
      sport_bets = @filtered_stats_bets.joins(odd: { market: :event }).where(events: { sport: sport })
      sport_won = sport_bets.won.count
      sport_lost = sport_bets.lost.count
      sport_settled = sport_won + sport_lost

      {
        sport: sport,
        total: sport_bets.count,
        won: sport_won,
        lost: sport_lost,
        win_rate: sport_settled > 0 ? (sport_won.to_f / sport_settled * 100).round(2) : 0,
        wagered: sport_bets.sum(:amount),
        payout: sport_bets.won.sum(:payout),
        profit: sport_bets.won.sum(:payout) - sport_bets.settled.sum(:amount)
      }
    end.sort_by { |s| s[:profit] }.reverse
  end

  def generate_csv
    CSV.generate do |csv|
      csv << [ "Date", "Sport", "Event", "Market", "Selection", "Odds", "Stake", "Status", "Payout", "Profit/Loss" ]

      @bets.each do |bet|
        event = bet.odd.market.event
        csv << [
          bet.created_at.strftime("%Y-%m-%d %H:%M"),
          event.sport,
          "#{event.home_team} vs #{event.away_team}",
          bet.odd.market.name,
          bet.odd.name,
          bet.odd.value,
          bet.amount,
          bet.status,
          bet.payout || 0,
          (bet.payout || 0) - bet.amount
        ]
      end
    end
  end
end
