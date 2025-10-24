class Odd < ApplicationRecord
  belongs_to :market
  has_many :bets, dependent: :restrict_with_error

  validates :name, :value, :status, presence: true
  validates :value, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[active suspended settled] }

  scope :active, -> { where(status: "active") }
end
