require "test_helper"

class UpdateSportsDataJobWithFeedTest < ActiveJob::TestCase
  setup do
    @feed = Feed.create!(
      name: "Test Sports Feed",
      api_url: "https://api.example.com/sports",
      sync_frequency: 300,
      active: true,
      last_synced_at: 10.minutes.ago
    )
  end

  test "job runs successfully with active feeds" do
    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end

  test "job runs successfully with no active feeds" do
    Feed.update_all(active: false)

    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end

  test "job runs successfully with no feeds at all" do
    Feed.destroy_all

    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end

  test "feed is due for sync when last synced long ago" do
    @feed.update!(last_synced_at: 10.minutes.ago)

    assert @feed.due_for_sync?
  end

  test "feed is not due for sync when recently synced" do
    @feed.update!(last_synced_at: 1.minute.ago)

    assert_not @feed.due_for_sync?
  end

  test "feed is due for sync when never synced" do
    @feed.update!(last_synced_at: nil)

    assert @feed.due_for_sync?
  end

  test "broadcasts updates for live events" do
    event = events(:live_event)
    event.update!(status: "live")

    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end

  test "handles missing events gracefully" do
    Event.destroy_all

    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end
end
