class BetSlipItem < ApplicationRecord
  belongs_to :bet_slip
  belongs_to :odd

  validates :stake, numericality: { greater_than: 0 }
  validates :odd_id, uniqueness: { scope: :bet_slip_id }
  validates :odd_value, presence: true

  before_validation :set_odd_value

  private

  def set_odd_value
    self.odd_value = odd.value if odd
  end
end
