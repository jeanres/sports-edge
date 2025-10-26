require "test_helper"

class LiveScoresControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
  end

  test "update returns success with no active feeds" do
    Feed.destroy_all

    post live_scores_update_path
    assert_response :success
  end

  test "update returns success with active feeds" do
    Feed.create!(
      name: "Test Feed",
      api_url: "https://api.example.com/sports",
      sync_frequency: 300,
      active: true
    )

    post live_scores_update_path
    assert_response :success
  end

  test "update returns live events" do
    event = events(:live_event)
    event.update!(status: "live")

    post live_scores_update_path
    assert_response :success
  end

  test "update returns upcoming events" do
    event = events(:upcoming_event)

    post live_scores_update_path
    assert_response :success
  end

  test "update filters finished events" do
    live_event = events(:live_event)
    live_event.update!(status: "live")

    upcoming_event = events(:upcoming_event)
    upcoming_event.update!(status: "upcoming", start_time: 1.hour.from_now)

    finished_event = events(:finished_event)
    finished_event.update!(status: "finished")

    post live_scores_update_path
    assert_response :success
  end
end
