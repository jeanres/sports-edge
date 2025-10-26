require "test_helper"

class FeedSyncServiceTest < ActiveSupport::TestCase
  def setup
    @feed = feeds(:one)
    @service = FeedSyncService.new(@feed)

    @sample_api_response = [
      {
        "id" => "event123",
        "sport_key" => "basketball",
        "home_team" => "Lakers",
        "away_team" => "Warriors",
        "commence_time" => "2025-10-25T20:00:00Z",
        "bookmakers" => [
          {
            "key" => "h2h",
            "markets" => [
              {
                "key" => "h2h",
                "outcomes" => [
                  { "name" => "Lakers", "price" => 1.85 },
                  { "name" => "Warriors", "price" => 2.10 }
                ]
              }
            ]
          }
        ]
      }
    ]
  end

  test "test_connection returns success with valid API" do
    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 200, body: @sample_api_response.to_json)

    result = @service.test_connection
    assert result[:success]
    assert_not_nil result[:data]
  end

  test "test_connection returns error with invalid API" do
    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 500, body: "Internal Server Error")

    result = @service.test_connection
    assert_not result[:success]
    assert_not_nil result[:error]
  end

  test "sync creates new event from API data" do
    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 200, body: @sample_api_response.to_json)

    assert_difference "Event.count", 1 do
      @service.sync
    end

    event = Event.find_by(external_id: "event123")
    assert_not_nil event
    assert_equal "basketball", event.sport
    assert_equal "Lakers", event.home_team
    assert_equal "Warriors", event.away_team
  end

  test "sync updates existing event" do
    event = Event.create!(
      external_id: "event123",
      sport: "basketball",
      home_team: "Lakers",
      away_team: "Warriors",
      start_time: 1.day.from_now,
      status: "upcoming"
    )

    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 200, body: @sample_api_response.to_json)

    assert_no_difference "Event.count" do
      @service.sync
    end

    event.reload
    assert_equal "Lakers", event.home_team
  end

  test "sync creates markets and odds" do
    @feed.update(field_mappings: {
      "external_id" => "id",
      "sport" => "sport_key",
      "home_team" => "home_team",
      "away_team" => "away_team",
      "start_time" => "commence_time",
      "markets" => "bookmakers",
      "market_name" => "key",
      "outcomes" => "markets.0.outcomes",
      "outcome_name" => "name",
      "outcome_price" => "price"
    })

    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 200, body: @sample_api_response.to_json)

    @service.sync

    event = Event.find_by(external_id: "event123")
    assert event.markets.any?

    market = event.markets.first
    assert_equal "h2h", market.name
    assert market.odds.any?

    lakers_odd = market.odds.find_by(name: "Lakers")
    assert_equal 1.85, lakers_odd.value
  end

  test "sync updates last_synced_at" do
    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 200, body: @sample_api_response.to_json)

    assert_changes -> { @feed.reload.last_synced_at } do
      @service.sync
    end
  end

  test "get_nested_value extracts nested fields" do
    data = {
      "team" => {
        "home" => "Lakers"
      }
    }

    value = @service.send(:get_nested_value, data, "team.home")
    assert_equal "Lakers", value
  end

  test "get_nested_value returns nil for missing fields" do
    data = { "team" => "Lakers" }
    value = @service.send(:get_nested_value, data, "missing.field")
    assert_nil value
  end
end
