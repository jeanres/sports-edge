class User < ApplicationRecord
  has_many :bets, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :balance, numericality: { greater_than_or_equal_to: 0 }

  after_initialize :set_default_balance, if: :new_record?

  private

  def set_default_balance
    self.balance ||= 1000.0
  end
end
