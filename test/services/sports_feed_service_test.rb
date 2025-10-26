require "test_helper"

class SportsFeedServiceTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @live_event = events(:live_event)
    @upcoming_event = events(:upcoming_event)
  end

  test "update_live_odds updates active odds values" do
    odd = @live_event.markets.first.odds.first
    original_value = odd.value

    SportsFeedService.update_live_odds

    odd.reload
    assert_not_equal original_value, odd.value
    assert odd.value >= 1.10
    assert odd.value <= 15.0
  end

  test "update_live_odds does not update odds for finished events" do
    finished_event = Event.create!(
      home_team: "Team A",
      away_team: "Team B",
      sport: "basketball",
      start_time: 3.hours.ago,
      status: "finished",
      home_score: 100,
      away_score: 95
    )
    market = finished_event.markets.create!(name: "Moneyline", market_type: "moneyline")
    odd = market.odds.create!(name: "Team A", value: 2.0, status: "active")

    original_value = odd.value
    SportsFeedService.update_live_odds

    odd.reload
    assert_equal original_value, odd.value
  end

  test "progress_live_events updates scores" do
    original_home_score = @live_event.home_score
    original_away_score = @live_event.away_score

    SportsFeedService.progress_live_events

    @live_event.reload
    assert @live_event.home_score >= original_home_score
    assert @live_event.away_score >= original_away_score
  end

  test "progress_live_events finishes events after 2 hours" do
    @live_event.update!(start_time: 2.hours.ago - 1.minute)

    SportsFeedService.progress_live_events

    @live_event.reload
    assert_equal "finished", @live_event.status
  end

  test "progress_live_events moves upcoming events to live" do
    @upcoming_event.update!(start_time: 1.minute.ago)

    SportsFeedService.progress_live_events

    @upcoming_event.reload
    assert_equal "live", @upcoming_event.status
  end

  test "finish_event settles bets and updates status" do
    odd = @live_event.markets.first.odds.first
    bet = Bet.create!(
      user: @user,
      odd: odd,
      amount: 50.0,
      status: "pending"
    )

    SportsFeedService.finish_event(@live_event)

    @live_event.reload
    bet.reload
    assert_equal "finished", @live_event.status
    assert_includes [ "won", "lost" ], bet.status
  end

  test "broadcast_event_to_live broadcasts append and remove" do
    assert_broadcasts("sports_updates", 2) do
      SportsFeedService.broadcast_event_to_live(@upcoming_event)
    end
  end

  test "broadcast_event_finished broadcasts remove" do
    assert_broadcasts("sports_updates", 1) do
      SportsFeedService.broadcast_event_finished(@live_event)
    end
  end
end
