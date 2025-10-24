class Admin::EventsController < ApplicationController
  def index
    @events = Event.includes(markets: :odds).order(start_time: :desc)

    if params[:sport].present?
      @events = @events.where(sport: params[:sport])
    end

    if params[:status].present?
      @events = @events.where(status: params[:status])
    end

    @events = @events.limit(50)

    @live_events = Event.live.count
    @upcoming_events = Event.upcoming.count
    @finished_events = Event.finished.count
    @sports = Event.distinct.pluck(:sport)
  end
end
