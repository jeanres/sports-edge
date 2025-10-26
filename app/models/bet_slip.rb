class BetSlip < ApplicationRecord
  belongs_to :user
  has_many :bet_slip_items, dependent: :destroy
  has_many :odds, through: :bet_slip_items

  validates :status, inclusion: { in: %w[active placed] }
  validates :bet_type, inclusion: { in: %w[single accumulator] }

  scope :active, -> { where(status: "active") }
  scope :placed, -> { where(status: "placed") }

  def calculate_totals
    return { total_stake: 0, total_odds: 0, potential_payout: 0 } if bet_slip_items.empty?

    items = bet_slip_items.includes(:odd).to_a
    stake = items.sum(&:stake)

    if bet_type == "accumulator"
      odds = items.map { |item| item.odd.value }.reduce(1, :*)
      payout = stake * odds
    else
      payout = items.sum { |item| item.stake * item.odd.value }
      odds = stake > 0 ? payout / stake : 0
    end

    { total_stake: stake, total_odds: odds, potential_payout: payout }
  end

  def validate_bets
    errors = []

    return errors if bet_slip_items.empty?

    bet_slip_items.includes(odd: { market: :event }).each do |item|
      event = item.odd.market.event

      if event.status == "finished" || event.status == "cancelled"
        errors << "Cannot bet on #{event.home_team} vs #{event.away_team} - event has #{event.status}"
      end
    end

    if bet_type == "accumulator" && bet_slip_items.count < 2
      errors << "Accumulator requires at least 2 selections"
    end

    event_ids = bet_slip_items.includes(odd: { market: :event }).map { |item| item.odd.market.event_id }
    duplicate_events = event_ids.group_by(&:itself).select { |_, v| v.size > 1 }.keys

    if duplicate_events.any?
      duplicate_events.each do |event_id|
        event = Event.find(event_id)
        errors << "Multiple selections from same event: #{event.home_team} vs #{event.away_team}"
      end
    end

    errors
  end

  def place_bets!
    items = bet_slip_items.includes(odd: { market: :event }).to_a
    return false if items.empty?

    validation_errors = validate_bets_cached(items)
    return { success: false, errors: validation_errors } if validation_errors.any?

    totals = calculate_totals
    total_stake_amount = totals[:total_stake]

    user.reload
    return { success: false, errors: [ "Insufficient balance" ] } unless user.balance >= total_stake_amount

    limit_check = user.can_place_bet?(total_stake_amount)
    return { success: false, errors: limit_check[:errors] } unless limit_check[:valid]

    ActiveRecord::Base.transaction do
      new_balance = user.balance - total_stake_amount
      raise ActiveRecord::Rollback if new_balance < 0

      user.update!(balance: new_balance)

      bet_records = items.map do |item|
        {
          user_id: user.id,
          odd_id: item.odd_id,
          amount: item.stake,
          status: "pending",
          created_at: Time.current,
          updated_at: Time.current
        }
      end

      Bet.insert_all!(bet_records)

      update!(status: "placed")
    end

    { success: true }
  rescue => e
    { success: false, errors: [ e.message ] }
  end

  private

  def validate_bets_cached(items)
    errors = []

    return errors if items.empty?

    items.each do |item|
      event = item.odd.market.event

      if event.status == "finished" || event.status == "cancelled"
        errors << "Cannot bet on #{event.home_team} vs #{event.away_team} - event has #{event.status}"
      end
    end

    if bet_type == "accumulator" && items.count < 2
      errors << "Accumulator requires at least 2 selections"
    end

    event_ids = items.map { |item| item.odd.market.event_id }
    duplicate_events = event_ids.group_by(&:itself).select { |_, v| v.size > 1 }.keys

    if duplicate_events.any?
      duplicate_events.each do |event_id|
        event = items.find { |item| item.odd.market.event_id == event_id }.odd.market.event
        errors << "Multiple selections from same event: #{event.home_team} vs #{event.away_team}"
      end
    end

    errors
  end
end
