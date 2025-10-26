class Admin::UsersController < ApplicationController
  def index
    @pagy, @users = pagy(User.all.order(created_at: :desc), items: 25)
    @total_users = User.count
    @total_balance = User.sum(:balance)
  end

  def show
    @user = User.find(params[:id])
    @stats = {
      total_bets_today: @user.total_bets_today,
      total_bets_week: @user.total_bets_this_week,
      total_bets_month: @user.total_bets_this_month,
      net_loss_today: @user.net_loss_today,
      net_loss_week: @user.net_loss_this_week,
      net_loss_month: @user.net_loss_this_month,
      session_duration: session_duration_minutes,
      total_bets: @user.bets.count,
      total_wagered: @user.bets.sum(:amount),
      total_won: @user.bets.won.count,
      total_payouts: @user.bets.won.sum(:payout),
      win_rate: calculate_win_rate
    }
  end

  def update
    @user = User.find(params[:id])
    if @user.update(user_params)
      redirect_to admin_user_path(@user), notice: "User settings updated successfully"
    else
      @stats = calculate_stats
      render :show
    end
  end

  private

  def user_params
    params.require(:user).permit(
      :daily_bet_limit,
      :weekly_bet_limit,
      :monthly_bet_limit,
      :daily_loss_limit,
      :weekly_loss_limit,
      :monthly_loss_limit,
      :session_time_limit
    )
  end

  def session_duration_minutes
    return 0 unless @user.last_session_start.present?
    ((Time.current - @user.last_session_start) / 60).round
  end

  def calculate_win_rate
    settled = @user.bets.settled.count
    return 0 if settled.zero?
    (@user.bets.won.count.to_f / settled * 100).round(2)
  end
end
