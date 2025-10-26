class Transaction < ApplicationRecord
  belongs_to :user

  validates :transaction_type, presence: true, inclusion: { in: %w[deposit withdraw] }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: %w[pending completed failed cancelled] }

  before_create :generate_reference_number
  after_create :process_transaction, if: :completed?
  after_update :process_transaction, if: -> { saved_change_to_status? && completed? }

  scope :deposits, -> { where(transaction_type: "deposit") }
  scope :withdrawals, -> { where(transaction_type: "withdraw") }
  scope :pending, -> { where(status: "pending") }
  scope :completed, -> { where(status: "completed") }

  def completed?
    status == "completed"
  end

  private

  def generate_reference_number
    self.reference_number = "TXN-#{Time.current.to_i}-#{SecureRandom.hex(4).upcase}"
  end

  def process_transaction
    case transaction_type
    when "deposit"
      user.update!(balance: user.balance + amount)
    when "withdraw"
      if user.balance >= amount
        user.update!(balance: user.balance - amount)
      else
        update!(status: "failed", notes: "Insufficient balance")
      end
    end
  end
end
