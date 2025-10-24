class UpdateSportsDataJob < ApplicationJob
  queue_as :default

  def perform
    SportsFeedService.update_live_odds
    SportsFeedService.progress_live_events
    broadcast_updates
  end

  private

  def broadcast_updates
    Event.includes(markets: :odds).find_each do |event|
      event.odds.each do |odd|
        Turbo::StreamsChannel.broadcast_replace_to(
          "sports_updates",
          target: ActionView::RecordIdentifier.dom_id(odd),
          partial: "home/odd_button",
          locals: { odd: odd, event: event }
        )
      end

      Turbo::StreamsChannel.broadcast_replace_to(
        "sports_updates",
        target: ActionView::RecordIdentifier.dom_id(event),
        partial: "home/event_card",
        locals: { event: event }
      )
    end
  end
end
