class User < ApplicationRecord
  has_many :bets, dependent: :destroy
  has_many :transactions, dependent: :destroy
  has_many :bet_slips, dependent: :destroy
  has_many :user_promotions, dependent: :destroy
  has_many :promotions, through: :user_promotions

  validates :email, presence: true, uniqueness: true
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
  validates :daily_bet_limit, :weekly_bet_limit, :monthly_bet_limit,
            :daily_loss_limit, :weekly_loss_limit, :monthly_loss_limit,
            numericality: { greater_than_or_equal_to: 0, allow_nil: true }
  validates :session_time_limit, numericality: { greater_than: 0, allow_nil: true }

  after_initialize :set_default_balance, if: :new_record?
  after_update :broadcast_balance_update, if: -> { saved_change_to_balance? }

  def active_bet_slip
    bet_slips.active.first_or_create(user: self)
  end

  def can_place_bet?(amount)
    errors = []

    if daily_bet_limit.present? && total_bets_today + amount > daily_bet_limit
      errors << "Daily betting limit of #{daily_bet_limit} would be exceeded"
    end

    if weekly_bet_limit.present? && total_bets_this_week + amount > weekly_bet_limit
      errors << "Weekly betting limit of #{weekly_bet_limit} would be exceeded"
    end

    if monthly_bet_limit.present? && total_bets_this_month + amount > monthly_bet_limit
      errors << "Monthly betting limit of #{monthly_bet_limit} would be exceeded"
    end

    if daily_loss_limit.present? && net_loss_today + amount > daily_loss_limit
      errors << "Daily loss limit of #{daily_loss_limit} would be exceeded"
    end

    if weekly_loss_limit.present? && net_loss_this_week + amount > weekly_loss_limit
      errors << "Weekly loss limit of #{weekly_loss_limit} would be exceeded"
    end

    if monthly_loss_limit.present? && net_loss_this_month + amount > monthly_loss_limit
      errors << "Monthly loss limit of #{monthly_loss_limit} would be exceeded"
    end

    if session_time_limit.present? && session_exceeded?
      errors << "Session time limit of #{session_time_limit} minutes has been exceeded"
    end

    { valid: errors.empty?, errors: errors }
  end

  def total_bets_today
    bets.where("created_at >= ?", Time.current.beginning_of_day).sum(:amount)
  end

  def total_bets_this_week
    bets.where("created_at >= ?", Time.current.beginning_of_week).sum(:amount)
  end

  def total_bets_this_month
    bets.where("created_at >= ?", Time.current.beginning_of_month).sum(:amount)
  end

  def net_loss_today
    calculate_net_loss(Time.current.beginning_of_day)
  end

  def net_loss_this_week
    calculate_net_loss(Time.current.beginning_of_week)
  end

  def net_loss_this_month
    calculate_net_loss(Time.current.beginning_of_month)
  end

  def session_exceeded?
    return false unless session_time_limit.present? && last_session_start.present?

    (Time.current - last_session_start) / 60 > session_time_limit
  end

  def start_session
    update(last_session_start: Time.current)
  end

  private

  def set_default_balance
    self.balance ||= 1000.0
  end

  def calculate_net_loss(from_time)
    period_bets = bets.where("created_at >= ?", from_time)
    total_wagered = period_bets.sum(:amount)
    total_payouts = period_bets.where(status: "won").sum(:payout)
    loss = total_wagered - total_payouts
    [ loss, 0 ].max
  end

  def broadcast_balance_update
    Turbo::StreamsChannel.broadcast_update_to(
      "user_#{id}_balance",
      target: "user-balance",
      html: ActionController::Base.helpers.number_with_precision(balance, precision: 2)
    )
  rescue => e
    Rails.logger.error "Failed to broadcast balance update for user #{id}: #{e.message}"
  end
end
