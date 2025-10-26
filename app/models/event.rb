class Event < ApplicationRecord
  has_many :markets, dependent: :destroy
  has_many :odds, through: :markets
  has_many :bets, through: :odds

  validates :sport, :home_team, :away_team, :start_time, :status, presence: true
  validates :status, inclusion: { in: %w[upcoming live finished cancelled] }

  scope :upcoming, -> { where(status: "upcoming").where("start_time > ?", Time.current).order(:start_time) }
  scope :live, -> { where(status: "live") }
  scope :finished, -> { where(status: "finished") }

  def settle_bets!
    return unless finished? || cancelled?

    ActiveRecord::Base.transaction do
      if cancelled?
        settle_as_cancelled
      else
        settle_with_results
      end

      update!(status: status == "cancelled" ? "cancelled" : "finished")
    end
  end

  private

  def settle_as_cancelled
    bets.pending.find_each do |bet|
      bet.user.update!(balance: bet.user.balance + bet.amount)
      bet.update!(status: "cancelled", payout: bet.amount)
    end
  end

  def settle_with_results
    markets.each do |market|
      winning_odd = determine_winning_odd(market)

      market.odds.each do |odd|
        odd_bets = odd.bets.pending

        if winning_odd && odd.id == winning_odd.id
          odd_bets.find_each do |bet|
            payout = bet.potential_winnings
            bet.user.update!(balance: bet.user.balance + payout)
            bet.update!(status: "won", payout: payout)
          end
          odd.update!(status: "settled")
        else
          odd_bets.update_all(status: "lost", payout: 0)
          odd.update!(status: "settled")
        end
      end
    end
  end

  def determine_winning_odd(market)
    case market.market_type
    when "match_winner"
      if home_score > away_score
        market.odds.find_by("name LIKE ?", "%#{home_team}%")
      elsif away_score > home_score
        market.odds.find_by("name LIKE ?", "%#{away_team}%")
      else
        market.odds.find_by("name LIKE ?", "%Draw%")
      end
    when "over_under"
      total_score = home_score.to_i + away_score.to_i
      if market.name =~ /(\d+\.?\d*)/
        line = $1.to_f
        if total_score > line
          market.odds.find_by("name LIKE ?", "%Over%")
        else
          market.odds.find_by("name LIKE ?", "%Under%")
        end
      end
    when "both_teams_to_score"
      if home_score.to_i > 0 && away_score.to_i > 0
        market.odds.find_by("name LIKE ?", "%Yes%")
      else
        market.odds.find_by("name LIKE ?", "%No%")
      end
    end
  end
end
