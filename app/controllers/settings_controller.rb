class SettingsController < ApplicationController
  before_action :set_user

  def show
    @stats = {
      total_bets_today: @user.total_bets_today,
      total_bets_week: @user.total_bets_this_week,
      total_bets_month: @user.total_bets_this_month,
      net_loss_today: @user.net_loss_today,
      net_loss_week: @user.net_loss_this_week,
      net_loss_month: @user.net_loss_this_month,
      session_duration: session_duration_minutes
    }
  end

  def update
    if @user.update(user_params)
      redirect_to settings_path, notice: "Settings updated successfully"
    else
      @stats = {
        total_bets_today: @user.total_bets_today,
        total_bets_week: @user.total_bets_this_week,
        total_bets_month: @user.total_bets_this_month,
        net_loss_today: @user.net_loss_today,
        net_loss_week: @user.net_loss_this_week,
        net_loss_month: @user.net_loss_this_month,
        session_duration: session_duration_minutes
      }
      render :show
    end
  end

  private

  def set_user
    @user = User.first
  end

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
end
