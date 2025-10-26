require "test_helper"

class TransactionsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get transactions_path
    assert_response :success
  end

  test "should get new" do
    get new_transaction_path
    assert_response :success
  end

  test "should post create" do
    post transactions_path, params: { transaction: { amount: 100, transaction_type: "deposit" } }
    assert_response :redirect
  end
end
