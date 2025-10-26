class Feed < ApplicationRecord
  validates :name, presence: true
  validates :api_url, presence: true, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) }
  validates :sync_frequency, numericality: { greater_than: 0 }

  scope :active, -> { where(active: true) }

  def sync_now
    SyncFeedJob.perform_later(id)
  end

  def due_for_sync?
    return true if last_synced_at.nil?
    last_synced_at < sync_frequency.seconds.ago
  end
end
