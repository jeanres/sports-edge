require "test_helper"

class Admin::FeedsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @feed = feeds(:one)
  end

  test "should get index" do
    get admin_feeds_url
    assert_response :success
  end

  test "should get new" do
    get new_admin_feed_url
    assert_response :success
  end

  test "should create feed" do
    assert_difference("Feed.count") do
      post admin_feeds_url, params: {
        feed: {
          name: "New Feed",
          api_url: "https://api.example.com/new",
          api_key: "new_key",
          sync_frequency: 600,
          active: true
        }
      }
    end

    assert_redirected_to admin_feed_url(Feed.last)
  end

  test "should not create invalid feed" do
    assert_no_difference("Feed.count") do
      post admin_feeds_url, params: {
        feed: {
          name: "",
          api_url: "invalid-url",
          sync_frequency: -1
        }
      }
    end

    assert_response :unprocessable_entity
  end

  test "should show feed" do
    get admin_feed_url(@feed)
    assert_response :success
  end

  test "should get edit" do
    get edit_admin_feed_url(@feed)
    assert_response :success
  end

  test "should update feed" do
    patch admin_feed_url(@feed), params: {
      feed: {
        name: "Updated Feed Name",
        sync_frequency: 900
      }
    }

    assert_redirected_to admin_feed_url(@feed)
    @feed.reload
    assert_equal "Updated Feed Name", @feed.name
    assert_equal 900, @feed.sync_frequency
  end

  test "should not update feed with invalid data" do
    patch admin_feed_url(@feed), params: {
      feed: {
        api_url: "invalid-url"
      }
    }

    assert_response :unprocessable_entity
  end

  test "should destroy feed" do
    assert_difference("Feed.count", -1) do
      delete admin_feed_url(@feed)
    end

    assert_redirected_to admin_feeds_url
  end

  test "should trigger sync" do
    assert_enqueued_with(job: SyncFeedJob, args: [ @feed.id ]) do
      post sync_admin_feed_url(@feed)
    end

    assert_redirected_to admin_feed_url(@feed)
  end

  test "should test connection successfully" do
    api_response = [ { "id" => "test", "sport" => "basketball" } ]

    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 200, body: api_response.to_json)

    get test_connection_admin_feed_url(@feed)

    assert_response :success
    json_response = JSON.parse(response.body)
    assert json_response["success"]
    assert_not_nil json_response["data"]
  end

  test "should handle test connection failure" do
    stub_request(:get, @feed.api_url)
      .with(query: { "apiKey" => @feed.api_key })
      .to_return(status: 500, body: "Server Error")

    get test_connection_admin_feed_url(@feed)

    assert_response :unprocessable_entity
    json_response = JSON.parse(response.body)
    assert_not json_response["success"]
    assert_not_nil json_response["error"]
  end
end
