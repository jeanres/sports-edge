class Market < ApplicationRecord
  belongs_to :event
  has_many :odds, dependent: :destroy

  validates :name, :market_type, presence: true
  validates :market_type, inclusion: { in: %w[moneyline spread over_under half quarter period inning innings btts margin race correct_score] }
end
