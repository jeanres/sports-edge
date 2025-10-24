class Bet < ApplicationRecord
  belongs_to :user
  belongs_to :odd

  validates :amount, :status, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[pending won lost cancelled] }

  before_create :deduct_from_balance
  after_update :process_payout, if: -> { saved_change_to_status? && won? }

  scope :pending, -> { where(status: "pending") }
  scope :won, -> { where(status: "won") }
  scope :lost, -> { where(status: "lost") }
  scope :settled, -> { where(status: %w[won lost]) }

  def won?
    status == "won"
  end

  private

  def deduct_from_balance
    if user.balance < amount
      errors.add(:amount, "Insufficient balance")
      throw(:abort)
    end

    user.update!(balance: user.balance - amount)
  end

  def process_payout
    user.update!(balance: user.balance + payout) if payout.present?
  end
end
