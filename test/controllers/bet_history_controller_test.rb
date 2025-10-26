require "test_helper"

class BetHistoryControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get bet_history_index_url
    assert_response :success
  end
end
