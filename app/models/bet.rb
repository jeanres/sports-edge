class Bet < ApplicationRecord
  belongs_to :user
  belongs_to :odd

  validates :amount, :status, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[pending won lost cancelled] }

  after_update :process_payout, if: -> { saved_change_to_status? && won? }
  after_update :broadcast_settlement, if: -> { saved_change_to_status? && (won? || lost?) }

  scope :pending, -> { where(status: "pending") }
  scope :won, -> { where(status: "won") }
  scope :lost, -> { where(status: "lost") }
  scope :settled, -> { where(status: %w[won lost]) }

  def won?
    status == "won"
  end

  def lost?
    status == "lost"
  end

  private

  def process_payout
    user.update!(balance: user.balance + payout) if payout.present?
  end

  def broadcast_settlement
    Turbo::StreamsChannel.broadcast_append_to(
      "user_#{user_id}_notifications",
      target: "notifications",
      partial: "shared/bet_notification",
      locals: { bet: self }
    )
  rescue => e
    Rails.logger.error "Failed to broadcast settlement for bet #{id}: #{e.message}"
  end
end
