namespace :sports_feed do
  desc "Update live odds and event scores"
  task update: :environment do
    UpdateSportsDataJob.perform_now
    puts "Sports data updated at #{Time.current}"
  end

  desc "Generate upcoming events"
  task generate: :environment do
    SportsFeedService.generate_upcoming_events(count: 10)
    puts "Generated 10 upcoming events"
  end

  desc "Clear all events"
  task clear: :environment do
    puts "Clearing all events..."
    BetSlipItem.delete_all
    BetSlip.delete_all
    Bet.delete_all
    Odd.delete_all
    Market.delete_all
    Event.delete_all
    puts "Cleared all events, markets, and odds"
    puts "Total events: #{Event.count}"
  end
end
