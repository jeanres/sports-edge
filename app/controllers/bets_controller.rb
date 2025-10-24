class BetsController < ApplicationController
  def index
    @user = User.first
    @bets = @user.bets.includes(odd: { market: :event }).order(created_at: :desc)
  end
end
