require "test_helper"

class SyncFeedJobTest < ActiveJob::TestCase
  test "performs sync with valid feed" do
    feed = feeds(:one)

    api_response = [
      {
        "id" => "test123",
        "sport_key" => "basketball",
        "home_team" => "Lakers",
        "away_team" => "Warriors",
        "commence_time" => "2025-10-25T20:00:00Z"
      }
    ]

    stub_request(:get, feed.api_url)
      .with(query: { "apiKey" => feed.api_key })
      .to_return(status: 200, body: api_response.to_json)

    SyncFeedJob.perform_now(feed.id)

    event = Event.find_by(external_id: "test123")
    assert_not_nil event
    assert_equal "basketball", event.sport
  end

  test "logs error when sync fails" do
    feed = feeds(:one)

    stub_request(:get, feed.api_url)
      .with(query: { "apiKey" => feed.api_key })
      .to_return(status: 500, body: "Internal Server Error")

    assert_raises(StandardError) do
      SyncFeedJob.perform_now(feed.id)
    end
  end

  test "raises error when feed not found" do
    assert_raises(ActiveRecord::RecordNotFound) do
      SyncFeedJob.perform_now(999999)
    end
  end
end
