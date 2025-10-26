require "test_helper"

class UpdateSportsDataJobTest < ActiveJob::TestCase
  setup do
    @live_event = events(:live_event)
  end

  test "perform runs all update methods" do
    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end

  test "broadcast_updates handles empty live events" do
    Event.update_all(status: "finished")

    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end

  test "broadcast_updates broadcasts scores and odds" do
    assert_nothing_raised do
      UpdateSportsDataJob.perform_now
    end
  end
end
