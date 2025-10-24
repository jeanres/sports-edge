class Event < ApplicationRecord
  has_many :markets, dependent: :destroy
  has_many :odds, through: :markets

  validates :sport, :home_team, :away_team, :start_time, :status, presence: true
  validates :status, inclusion: { in: %w[upcoming live finished cancelled] }

  scope :upcoming, -> { where(status: "upcoming").where("start_time > ?", Time.current).order(:start_time) }
  scope :live, -> { where(status: "live") }
  scope :finished, -> { where(status: "finished") }
end
