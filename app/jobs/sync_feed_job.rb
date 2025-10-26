class SyncFeedJob < ApplicationJob
  queue_as :default

  def perform(feed_id)
    feed = Feed.find(feed_id)
    service = FeedSyncService.new(feed)
    service.sync
  rescue StandardError => e
    Rails.logger.error("SyncFeedJob failed for feed #{feed_id}: #{e.message}")
    raise
  end
end
