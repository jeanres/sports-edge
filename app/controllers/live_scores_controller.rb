class LiveScoresController < ApplicationController
  skip_before_action :verify_authenticity_token

  def update
    if Feed.active.none?
      SportsFeedService.update_live_odds
      SportsFeedService.progress_live_events
    end

    @live_events = Event.where(status: "live").includes(markets: :odds)
    @upcoming_events = Event.where(status: "upcoming").where("start_time > ?", Time.current).order(start_time: :asc).limit(10).includes(markets: :odds)

    render turbo_stream: [
      turbo_stream.replace("live-events", partial: "home/events_list", locals: { events: @live_events }),
      turbo_stream.replace("upcoming-events", partial: "home/events_list", locals: { events: @upcoming_events })
    ]
  end
end
