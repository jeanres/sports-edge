require "test_helper"

class BetTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @user.update!(balance: 100.0)
    @odd = odds(:live_lakers)
  end

  test "valid bet requires amount and status" do
    bet = Bet.new(user: @user, odd: @odd, amount: 10.0, status: "pending")
    assert bet.valid?
  end

  test "invalid without amount" do
    bet = Bet.new(user: @user, odd: @odd, status: "pending")
    assert_not bet.valid?
    assert_includes bet.errors[:amount], "can't be blank"
  end

  test "invalid without status" do
    bet = Bet.new(user: @user, odd: @odd, amount: 10.0)
    assert_not bet.valid?
    assert_includes bet.errors[:status], "can't be blank"
  end

  test "amount must be greater than zero" do
    bet = Bet.new(user: @user, odd: @odd, amount: 0, status: "pending")
    assert_not bet.valid?
    assert_includes bet.errors[:amount], "must be greater than 0"
  end

  test "status must be valid" do
    bet = Bet.new(user: @user, odd: @odd, amount: 10.0, status: "invalid_status")
    assert_not bet.valid?
    assert_includes bet.errors[:status], "is not included in the list"
  end

  test "balance not deducted on creation" do
    initial_balance = @user.balance

    Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "pending")

    assert_equal initial_balance, @user.reload.balance
  end

  test "won? returns true for won status" do
    bet = Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "won")
    assert bet.won?
  end

  test "won? returns false for other statuses" do
    bet = Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "pending")
    assert_not bet.won?
  end

  test "lost? returns true for lost status" do
    bet = Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "lost")
    assert bet.lost?
  end

  test "lost? returns false for other statuses" do
    bet = Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "pending")
    assert_not bet.lost?
  end

  test "process_payout adds winnings to balance" do
    bet = Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "pending", payout: 21.0)
    initial_balance = @user.balance

    bet.update!(status: "won")

    assert_equal initial_balance + 21.0, @user.reload.balance
  end

  test "no payout for lost bets" do
    bet = Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "pending")
    initial_balance = @user.balance

    bet.update!(status: "lost")

    assert_equal initial_balance, @user.reload.balance
  end

  test "scopes filter by status correctly" do
    Bet.where(user: @user).destroy_all

    Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "pending")
    Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "won")
    Bet.create!(user: @user, odd: @odd, amount: 10.0, status: "lost")

    assert_equal 1, Bet.where(user: @user).pending.count
    assert_equal 1, Bet.where(user: @user).won.count
    assert_equal 1, Bet.where(user: @user).lost.count
    assert_equal 2, Bet.where(user: @user).settled.count
  end
end
