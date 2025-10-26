require "test_helper"

class BetSlipTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @user.update!(balance: 1000.0, daily_bet_limit: 500.0)
    @bet_slip = BetSlip.create!(user: @user, status: "active", bet_type: "single")
    @live_odd1 = odds(:live_lakers)
    @live_odd2 = odds(:live_heat)
  end

  test "calculate_totals returns zero for empty bet slip" do
    totals = @bet_slip.calculate_totals
    assert_equal 0, totals[:total_stake]
    assert_equal 0, totals[:total_odds]
    assert_equal 0, totals[:potential_payout]
  end

  test "calculate_totals for single bets sums individual payouts" do
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 10.0)
    @bet_slip.bet_slip_items.create!(odd: @live_odd2, stake: 20.0)

    totals = @bet_slip.calculate_totals

    assert_equal 30.0, totals[:total_stake]
    expected_payout = (10.0 * @live_odd1.value) + (20.0 * @live_odd2.value)
    assert_in_delta expected_payout, totals[:potential_payout], 0.01
  end

  test "calculate_totals for accumulator multiplies odds" do
    @bet_slip.update!(bet_type: "accumulator")
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 10.0)
    @bet_slip.bet_slip_items.create!(odd: @live_odd2, stake: 10.0)

    totals = @bet_slip.calculate_totals

    assert_equal 20.0, totals[:total_stake]
    expected_odds = @live_odd1.value * @live_odd2.value
    expected_payout = 20.0 * expected_odds
    assert_in_delta expected_odds, totals[:total_odds], 0.01
    assert_in_delta expected_payout, totals[:potential_payout], 0.01
  end

  test "validate_bets rejects finished events" do
    event = events(:live_event)
    event.update!(status: "finished")
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 10.0)

    errors = @bet_slip.validate_bets

    assert errors.any? { |e| e.include?("event has finished") }
  end

  test "validate_bets rejects cancelled events" do
    event = events(:live_event)
    event.update!(status: "cancelled")
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 10.0)

    errors = @bet_slip.validate_bets

    assert errors.any? { |e| e.include?("event has cancelled") }
  end

  test "validate_bets requires at least 2 selections for accumulator" do
    @bet_slip.update!(bet_type: "accumulator")
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 10.0)

    errors = @bet_slip.validate_bets

    assert errors.any? { |e| e.include?("Accumulator requires at least 2 selections") }
  end

  test "validate_bets rejects duplicate events" do
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 10.0)
    @bet_slip.bet_slip_items.create!(odd: @live_odd2, stake: 10.0)

    errors = @bet_slip.validate_bets

    assert errors.any? { |e| e.include?("Multiple selections from same event") }
  end

  test "place_bets! successfully places single bets" do
    initial_bet_count = Bet.count
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 50.0)
    initial_balance = @user.balance

    result = @bet_slip.place_bets!

    assert result[:success]
    assert_equal "placed", @bet_slip.reload.status
    assert_equal initial_bet_count + 1, Bet.count
    assert_equal initial_balance - 50.0, @user.reload.balance
  end

  test "place_bets! successfully places accumulator bets" do
    initial_bet_count = Bet.count
    @bet_slip.update!(bet_type: "accumulator")
    upcoming_odd = odds(:upcoming_patriots)
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 25.0)
    @bet_slip.bet_slip_items.create!(odd: upcoming_odd, stake: 25.0)
    initial_balance = @user.balance

    result = @bet_slip.place_bets!

    assert result[:success]
    assert_equal "placed", @bet_slip.reload.status
    assert_equal initial_bet_count + 2, Bet.count
    assert_equal initial_balance - 50.0, @user.reload.balance
  end

  test "place_bets! uses bulk insert for multiple bets" do
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 10.0)
    @bet_slip.bet_slip_items.create!(odd: odds(:upcoming_patriots), stake: 10.0)

    assert_difference "Bet.count", 2 do
      @bet_slip.place_bets!
    end
  end

  test "place_bets! deducts balance only once in transaction" do
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 50.0)
    initial_balance = @user.balance

    @bet_slip.place_bets!

    assert_equal initial_balance - 50.0, @user.reload.balance
  end

  test "place_bets! fails with insufficient balance" do
    initial_bet_count = Bet.count
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 2000.0)

    result = @bet_slip.place_bets!

    assert_not result[:success]
    assert result[:errors].any? { |e| e.include?("Insufficient balance") }
    assert_equal initial_bet_count, Bet.count
  end

  test "place_bets! fails validation and does not deduct balance" do
    event = events(:live_event)
    event.update!(status: "finished")
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 50.0)
    initial_balance = @user.balance

    result = @bet_slip.place_bets!

    assert_not result[:success]
    assert result[:errors].any?
    assert_equal initial_balance, @user.reload.balance
  end

  test "place_bets! rolls back transaction on error" do
    @bet_slip.bet_slip_items.create!(odd: @live_odd1, stake: 50.0)
    initial_balance = @user.balance

    Bet.define_singleton_method(:insert_all!) do |_records|
      raise ActiveRecord::RecordInvalid
    end

    result = @bet_slip.place_bets!

    assert_not result[:success]
    assert_equal initial_balance, @user.reload.balance
    assert_equal "active", @bet_slip.reload.status
  ensure
    Bet.singleton_class.send(:remove_method, :insert_all!) if Bet.singleton_class.method_defined?(:insert_all!)
  end

  test "place_bets! returns empty on empty bet slip" do
    result = @bet_slip.place_bets!

    assert_equal false, result
  end
end
