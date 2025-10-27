namespace :sports do
  desc "Regenerate all events with better timing"
  task regenerate_events: :environment do
    puts "Clearing old events, markets, odds, and bets..."
    
    # Delete in correct order to respect foreign key constraints
    BetSlipItem.delete_all
    BetSlip.delete_all
    Bet.delete_all
    Odd.delete_all
    Market.delete_all
    Event.delete_all
    
    puts "Generating new events..."
    SportsFeedService.generate_upcoming_events(count: 15)
    
    # Create a few live events for testing
    3.times do |i|
      sport = SportsFeedService::SPORTS.sample
      teams = SportsFeedService::TEAMS[sport].sample(2)
      
      event = Event.create!(
        sport: sport,
        home_team: teams[0],
        away_team: teams[1],
        start_time: (5 + i * 10).minutes.ago,
        status: "live",
        home_score: rand(0..5),
        away_score: rand(0..5)
      )
      
      SportsFeedService.create_markets_for_event(event)
    end
    
    puts "✅ Successfully generated:"
    puts "  - #{Event.upcoming.count} upcoming events"
    puts "  - #{Event.live.count} live events"
    puts "  - #{Market.count} markets"
    puts "  - #{Odd.count} odds"
  end
end
