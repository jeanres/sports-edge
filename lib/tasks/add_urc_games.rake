namespace :urc do
  desc "Add this weekend's URC rugby games"
  task add_games: :environment do
    puts "Adding URC Rugby games for this weekend..."

    base_time = Time.current.beginning_of_week + 5.days + 14.hours

    urc_teams = [
      "Leinster", "Munster", "Ulster", "Connacht",
      "Glasgow Warriors", "Edinburgh", "Scarlets", "Ospreys",
      "Bulls", "Stormers", "Sharks", "Lions",
      "Benetton", "Zebre", "Dragons", "Cardiff"
    ]

    puts "Adding historical URC games (last 10 rounds)..."
    historical_games = [
      { home: "Leinster", away: "Bulls", home_score: 31, away_score: 24, weeks_ago: 10 },
      { home: "Munster", away: "Sharks", home_score: 28, away_score: 14, weeks_ago: 10 },
      { home: "Glasgow Warriors", away: "Stormers", home_score: 17, away_score: 20, weeks_ago: 10 },
      { home: "Ulster", away: "Benetton", home_score: 35, away_score: 19, weeks_ago: 9 },
      { home: "Connacht", away: "Zebre", home_score: 42, away_score: 12, weeks_ago: 9 },
      { home: "Edinburgh", away: "Dragons", home_score: 24, away_score: 10, weeks_ago: 9 },
      { home: "Ospreys", away: "Cardiff", home_score: 22, away_score: 22, weeks_ago: 8 },
      { home: "Scarlets", away: "Lions", home_score: 28, away_score: 31, weeks_ago: 8 },
      { home: "Leinster", away: "Munster", home_score: 34, away_score: 19, weeks_ago: 7 },
      { home: "Bulls", away: "Ulster", home_score: 29, away_score: 20, weeks_ago: 7 },
      { home: "Stormers", away: "Edinburgh", home_score: 38, away_score: 7, weeks_ago: 7 },
      { home: "Sharks", away: "Connacht", home_score: 33, away_score: 27, weeks_ago: 6 },
      { home: "Benetton", away: "Glasgow Warriors", home_score: 10, away_score: 28, weeks_ago: 6 },
      { home: "Zebre", away: "Ospreys", home_score: 15, away_score: 24, weeks_ago: 6 },
      { home: "Dragons", away: "Scarlets", home_score: 17, away_score: 20, weeks_ago: 5 },
      { home: "Cardiff", away: "Leinster", home_score: 13, away_score: 40, weeks_ago: 5 },
      { home: "Lions", away: "Munster", home_score: 23, away_score: 21, weeks_ago: 5 },
      { home: "Glasgow Warriors", away: "Bulls", home_score: 35, away_score: 17, weeks_ago: 4 },
      { home: "Connacht", away: "Benetton", home_score: 29, away_score: 24, weeks_ago: 4 },
      { home: "Ulster", away: "Cardiff", home_score: 28, away_score: 15, weeks_ago: 4 },
      { home: "Edinburgh", away: "Sharks", home_score: 20, away_score: 36, weeks_ago: 3 },
      { home: "Ospreys", away: "Dragons", home_score: 31, away_score: 14, weeks_ago: 3 },
      { home: "Scarlets", away: "Zebre", home_score: 38, away_score: 5, weeks_ago: 3 },
      { home: "Munster", away: "Stormers", home_score: 26, away_score: 22, weeks_ago: 2 },
      { home: "Leinster", away: "Glasgow Warriors", home_score: 43, away_score: 20, weeks_ago: 2 },
      { home: "Bulls", away: "Lions", home_score: 44, away_score: 10, weeks_ago: 2 },
      { home: "Stormers", away: "Connacht", home_score: 24, away_score: 17, weeks_ago: 1 },
      { home: "Sharks", away: "Edinburgh", home_score: 38, away_score: 24, weeks_ago: 1 },
      { home: "Benetton", away: "Scarlets", home_score: 22, away_score: 25, weeks_ago: 1 },
      { home: "Zebre", away: "Ulster", home_score: 10, away_score: 31, weeks_ago: 1 }
    ]

    historical_games.each do |game|
      event_time = Time.current - game[:weeks_ago].weeks
      Event.create!(
        home_team: game[:home],
        away_team: game[:away],
        sport: "rugby",
        start_time: event_time,
        status: "finished",
        home_score: game[:home_score],
        away_score: game[:away_score]
      )
      puts "Created historical: #{game[:home]} #{game[:home_score]} - #{game[:away_score]} #{game[:away]}"
    end

    puts "\nAdding upcoming URC games for this weekend..."

    urc_games = [
      { home: "Leinster", away: "Munster", time: base_time + 1.hour },
      { home: "Ulster", away: "Connacht", time: base_time + 3.hours },
      { home: "Glasgow Warriors", away: "Edinburgh", time: base_time + 5.hours },
      { home: "Scarlets", away: "Ospreys", time: base_time + 1.day },
      { home: "Bulls", away: "Stormers", time: base_time + 1.day + 2.hours },
      { home: "Sharks", away: "Lions", time: base_time + 1.day + 4.hours },
      { home: "Benetton", away: "Zebre", time: base_time + 2.days },
      { home: "Dragons", away: "Cardiff", time: base_time + 2.days + 2.hours }
    ]

    urc_games.each do |game|
      existing_event = Event.find_by(
        home_team: game[:home],
        away_team: game[:away],
        sport: "rugby",
        start_time: game[:time]
      )

      if existing_event
        puts "Skipped (already exists): #{game[:home]} vs #{game[:away]}"
        next
      end

      event = Event.create!(
        home_team: game[:home],
        away_team: game[:away],
        sport: "rugby",
        start_time: game[:time],
        status: "upcoming",
        home_score: 0,
        away_score: 0
      )

      home_odds = rand(1.5..3.0).round(2)
      away_odds = (4.0 - home_odds + rand(-0.5..0.5)).round(2)
      draw_odds = rand(15.0..25.0).round(2)

      h2h_market = event.markets.create!(name: "Head to Head", market_type: "moneyline")
      h2h_market.odds.create!(name: game[:home], value: home_odds, status: "active")
      h2h_market.odds.create!(name: game[:away], value: away_odds, status: "active")
      h2h_market.odds.create!(name: "Draw", value: draw_odds, status: "active")

      handicap_value = rand(-12..12)
      handicap_market = event.markets.create!(name: "Handicap", market_type: "spread")
      handicap_market.odds.create!(name: "#{game[:home]} #{handicap_value > 0 ? '+' : ''}#{handicap_value}", value: rand(1.8..2.2).round(2), status: "active")
      handicap_market.odds.create!(name: "#{game[:away]} #{handicap_value > 0 ? '-' : '+'}#{handicap_value.abs}", value: rand(1.8..2.2).round(2), status: "active")

      total_points = rand(45..65)
      totals_market = event.markets.create!(name: "Total Points", market_type: "over_under")
      totals_market.odds.create!(name: "Over #{total_points}", value: rand(1.8..2.1).round(2), status: "active")
      totals_market.odds.create!(name: "Under #{total_points}", value: rand(1.8..2.1).round(2), status: "active")

      puts "Created: #{game[:home]} vs #{game[:away]} - #{game[:time].strftime('%a %H:%M')}"
    end

    puts "\nSuccessfully added #{urc_games.count} URC rugby games!"
    puts "Total events: #{Event.where(sport: 'rugby').count}"
  end
end
