class HomeController < ApplicationController
  def index
    @user = User.first

    @live_events = Event.live.includes(markets: :odds).order(start_time: :desc)
    @upcoming_events = Event.upcoming.includes(markets: :odds)

    if params[:sport].present?
      @live_events = @live_events.where(sport: params[:sport])
      @upcoming_events = @upcoming_events.where(sport: params[:sport])
    end

    @upcoming_events = @upcoming_events.limit(10)

    @next_event = Event.upcoming.order(:start_time).first
    @recent_winners = Bet.includes(odd: { market: :event }).where(status: "won").order(updated_at: :desc).limit(10)
    @sports = Event.distinct.pluck(:sport)
  end
end
