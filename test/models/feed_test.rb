require "test_helper"

class FeedTest < ActiveSupport::TestCase
  self.use_transactional_tests = true

  test "should be valid with required attributes" do
    feed = Feed.new(
      name: "Test Feed",
      api_url: "https://api.example.com/odds",
      sync_frequency: 300
    )
    assert feed.valid?
  end

  test "should require name" do
    feed = Feed.new(api_url: "https://api.example.com/odds", sync_frequency: 300)
    assert_not feed.valid?
    assert_includes feed.errors[:name], "can't be blank"
  end

  test "should require api_url" do
    feed = Feed.new(name: "Test Feed", sync_frequency: 300)
    assert_not feed.valid?
    assert_includes feed.errors[:api_url], "can't be blank"
  end

  test "should validate api_url format" do
    feed = Feed.new(name: "Test Feed", api_url: "not-a-url", sync_frequency: 300)
    assert_not feed.valid?
    assert_includes feed.errors[:api_url], "is invalid"
  end

  test "should validate sync_frequency is positive" do
    feed = Feed.new(name: "Test Feed", api_url: "https://api.example.com", sync_frequency: -1)
    assert_not feed.valid?
    assert_includes feed.errors[:sync_frequency], "must be greater than 0"
  end

  test "active scope returns only active feeds" do
    active_feed = Feed.create!(name: "Active", api_url: "https://api.example.com", active: true, sync_frequency: 300)
    inactive_feed = Feed.create!(name: "Inactive", api_url: "https://api.example.com", active: false, sync_frequency: 300)

    active_feeds = Feed.active
    assert_includes active_feeds, active_feed
    assert_not_includes active_feeds, inactive_feed
  end

  test "due_for_sync? returns true when never synced" do
    feed = Feed.create!(name: "Test", api_url: "https://api.example.com", sync_frequency: 300, last_synced_at: nil)
    assert feed.due_for_sync?
  end

  test "due_for_sync? returns true when sync_frequency has passed" do
    feed = Feed.create!(name: "Test", api_url: "https://api.example.com", sync_frequency: 300, last_synced_at: 10.minutes.ago)
    assert feed.due_for_sync?
  end

  test "due_for_sync? returns false when sync_frequency has not passed" do
    feed = Feed.create!(name: "Test", api_url: "https://api.example.com", sync_frequency: 300, last_synced_at: 1.minute.ago)
    assert_not feed.due_for_sync?
  end

  test "sync_now enqueues SyncFeedJob" do
    feed = Feed.create!(name: "Test", api_url: "https://api.example.com", sync_frequency: 300)
    assert_enqueued_with(job: SyncFeedJob, args: [ feed.id ]) do
      feed.sync_now
    end
  end
end
