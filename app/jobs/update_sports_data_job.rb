class UpdateSportsDataJob < ApplicationJob
  queue_as :default

  def perform
    cleanup_old_cable_messages

    if Feed.active.any?
      sync_active_feeds
    else
      use_dummy_feed
    end

    broadcast_updates
  end

  private

  def sync_active_feeds
    Feed.active.each do |feed|
      feed.sync_now if feed.due_for_sync?
    end
  rescue => e
    Rails.logger.error "Failed to sync active feeds: #{e.message}"
  end

  def use_dummy_feed
    SportsFeedService.update_live_odds
    SportsFeedService.progress_live_events
  rescue => e
    Rails.logger.error "Failed to update dummy feed data: #{e.message}"
  end

  def cleanup_old_cable_messages
    return unless defined?(SolidCable::Message)
    
    SolidCable::Message.where("created_at < ?", 30.seconds.ago).delete_all
  rescue ActiveRecord::ConnectionNotEstablished => e
    Rails.logger.debug "Cable database not accessible from job worker: #{e.message}"
  rescue => e
    Rails.logger.error "Failed to cleanup cable messages: #{e.message}"
  end

  def broadcast_updates
    live_events = Event.where(status: "live").includes(markets: { odds: [] }).order(start_time: :desc)

    return if live_events.empty?

    broadcast_score_updates(live_events)
    broadcast_odds_updates(live_events)
  rescue => e
    Rails.logger.error "Failed to broadcast updates: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
  end

  def broadcast_score_updates(live_events)
    live_events.each do |event|
      next unless event.id.present?
      
      [ "home", "away" ].each do |team|
        target_id = "event_#{event.id}_#{team}_score"
        score = event.public_send("#{team}_score")
        
        Turbo::StreamsChannel.broadcast_update_to(
          "sports_updates",
          target: target_id,
          html: %(<span class="text-2xl md:text-3xl font-bold text-green-400">#{score}</span>)
        )
      end
    end
  rescue => e
    Rails.logger.error "Failed to broadcast score updates: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
  end

  def broadcast_odds_updates(live_events)
    odds_to_broadcast = live_events.flat_map { |event| event.markets.flat_map(&:odds) }.compact

    odds_to_broadcast.each do |odd|
      next unless odd.id.present?
      
      ApplicationController.render(
        partial: "home/odd_button",
        locals: { odd: odd }
      ).then do |html|
        Turbo::StreamsChannel.broadcast_replace_to(
          "sports_updates",
          target: "odd_#{odd.id}",
          html: html
        )
      end
    end
  rescue => e
    Rails.logger.error "Failed to broadcast odds updates: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
  end
end
