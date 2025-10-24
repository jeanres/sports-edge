class Promotion < ApplicationRecord
  has_many :user_promotions
  has_many :users, through: :user_promotions

  validates :title, presence: true
  validates :promotion_type, presence: true, inclusion: { in: %w[deposit_bonus free_bet cashback] }

  scope :active, -> { where(active: true).where("start_date <= ? AND end_date >= ?", Time.current, Time.current) }
  scope :upcoming, -> { where(active: true).where("start_date > ?", Time.current) }

  def calculate_bonus(deposit_amount)
    case promotion_type
    when "deposit_bonus"
      if bonus_percentage.present?
        bonus = deposit_amount * (bonus_percentage / 100.0)
        max_bonus.present? ? [ bonus, max_bonus ].min : bonus
      elsif bonus_amount.present?
        bonus_amount
      else
        0
      end
    else
      0
    end
  end

  def eligible?(user, deposit_amount)
    return false unless active?
    return false if Time.current < start_date || Time.current > end_date
    return false if min_deposit.present? && deposit_amount < min_deposit
    return false if user_promotions.where(user: user).exists?
    true
  end
end
