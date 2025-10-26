class BetSlipsController < ApplicationController
  before_action :set_user
  before_action :set_bet_slip

  def show
    @bet_slip_items = @bet_slip.bet_slip_items.includes(odd: { market: :event })
    totals = @bet_slip.calculate_totals
    render json: {
      items: @bet_slip_items.map { |item| format_item(item) },
      total_stake: totals[:total_stake],
      total_odds: totals[:total_odds],
      potential_payout: totals[:potential_payout],
      bet_type: @bet_slip.bet_type,
      item_count: @bet_slip_items.count
    }
  end

  def add_item
    odd = Odd.find(params[:odd_id])
    stake = params[:stake].to_f || 10.0

    item = @bet_slip.bet_slip_items.find_or_initialize_by(odd: odd)
    item.stake = stake

    if item.save
      render json: { success: true, message: "Added to bet slip" }
    else
      render json: { success: false, errors: item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def remove_item
    item = @bet_slip.bet_slip_items.find(params[:id])
    item.destroy
    render json: { success: true, message: "Removed from bet slip" }
  end

  def update_stake
    item = @bet_slip.bet_slip_items.find(params[:id])
    if item.update(stake: params[:stake])
      render json: { success: true }
    else
      render json: { success: false, errors: item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update_bet_type
    if @bet_slip.update(bet_type: params[:bet_type])
      render json: { success: true }
    else
      render json: { success: false, errors: @bet_slip.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def clear
    @bet_slip.bet_slip_items.destroy_all
    render json: { success: true, message: "Bet slip cleared" }
  end

  def place
    result = @bet_slip.place_bets!

    if result[:success]
      render json: {
        success: true,
        message: "Bets placed successfully!",
        new_balance: @user.balance
      }
    else
      render json: {
        success: false,
        errors: result[:errors]
      }, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = User.first
  end

  def set_bet_slip
    @bet_slip = @user.active_bet_slip
  end

  def format_item(item)
    {
      id: item.id,
      odd_id: item.odd_id,
      odd_name: item.odd.name,
      odd_value: item.odd.value,
      stake: item.stake,
      potential_win: item.stake * item.odd.value,
      event: {
        home_team: item.odd.market.event.home_team,
        away_team: item.odd.market.event.away_team,
        sport: item.odd.market.event.sport
      },
      market: {
        name: item.odd.market.market_type
      }
    }
  end
end
