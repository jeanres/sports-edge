require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get settings_path
    assert_response :success
  end

  test "should patch update" do
    patch settings_path, params: { user: { email: "test@example.com" } }
    assert_response :redirect
  end
end
