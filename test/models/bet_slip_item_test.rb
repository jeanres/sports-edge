require "test_helper"

class BetSlipItemTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @bet_slip = BetSlip.create!(user: @user, status: "active", bet_type: "single")
    @odd = odds(:live_lakers)
  end

  test "valid bet slip item requires bet_slip, odd, and stake" do
    item = BetSlipItem.new(bet_slip: @bet_slip, odd: @odd, stake: 10.0)
    assert item.valid?
  end

  test "invalid without bet_slip" do
    item = BetSlipItem.new(odd: @odd, stake: 10.0)
    assert_not item.valid?
  end

  test "invalid without odd" do
    item = BetSlipItem.new(bet_slip: @bet_slip, stake: 10.0)
    assert_not item.valid?
  end

  test "invalid without stake" do
    item = BetSlipItem.new(bet_slip: @bet_slip, odd: @odd)
    assert_not item.valid?
  end

  test "stake must be greater than zero" do
    item = BetSlipItem.new(bet_slip: @bet_slip, odd: @odd, stake: 0)
    assert_not item.valid?
  end

  test "no automatic bet slip recalculation on save" do
    @bet_slip.update!(total_stake: 0, potential_payout: 0)

    BetSlipItem.create!(bet_slip: @bet_slip, odd: @odd, stake: 10.0)

    assert_equal 0, @bet_slip.reload.total_stake
    assert_equal 0, @bet_slip.reload.potential_payout
  end

  test "no automatic bet slip recalculation on destroy" do
    item = BetSlipItem.create!(bet_slip: @bet_slip, odd: @odd, stake: 10.0)
    @bet_slip.update!(total_stake: 10.0, potential_payout: 21.0)

    item.destroy

    assert_equal 10.0, @bet_slip.reload.total_stake
    assert_equal 21.0, @bet_slip.reload.potential_payout
  end

  test "belongs to bet_slip" do
    item = BetSlipItem.create!(bet_slip: @bet_slip, odd: @odd, stake: 10.0)
    assert_equal @bet_slip, item.bet_slip
  end

  test "belongs to odd" do
    item = BetSlipItem.create!(bet_slip: @bet_slip, odd: @odd, stake: 10.0)
    assert_equal @odd, item.odd
  end

  test "multiple items can belong to same bet slip" do
    BetSlipItem.create!(bet_slip: @bet_slip, odd: @odd, stake: 10.0)
    BetSlipItem.create!(bet_slip: @bet_slip, odd: odds(:live_heat), stake: 20.0)

    assert_equal 2, @bet_slip.bet_slip_items.count
  end
end
