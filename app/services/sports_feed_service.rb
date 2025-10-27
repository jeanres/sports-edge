class SportsFeedService
  SPORTS = %w[football basketball hockey baseball].freeze
  TEAMS = {
    "football" => [ "Patriots", "Cowboys", "49ers", "Packers", "Chiefs", "Ravens", "Steelers", "Broncos" ],
    "basketball" => [ "Lakers", "Celtics", "Warriors", "Bulls", "Heat", "Nets", "Mavericks", "Suns" ],
    "hockey" => [ "Bruins", "Maple Leafs", "Canadiens", "Rangers", "Blackhawks", "Red Wings", "Penguins", "Capitals" ],
    "baseball" => [ "Yankees", "Red Sox", "Dodgers", "Giants", "Cubs", "Cardinals", "Astros", "Braves" ]
  }.freeze

  def self.generate_upcoming_events(count: 10)
    count.times do |i|
      sport = SPORTS.sample
      teams = TEAMS[sport].sample(2)

      # Generate events spread over the next 7 days
      # First few events are sooner (next few hours), rest spread over coming days
      if i < 3
        # Next 2-8 hours
        start_time = (2 + i * 2).hours.from_now + rand(0..30).minutes
      else
        # Over the next 1-7 days
        start_time = rand(1..7).days.from_now + rand(0..23).hours + rand(0..59).minutes
      end

      event = Event.create!(
        sport: sport,
        home_team: teams[0],
        away_team: teams[1],
        start_time: start_time,
        status: "upcoming",
        home_score: 0,
        away_score: 0
      )

      create_markets_for_event(event)
    end
  end

  def self.create_markets_for_event(event)
    moneyline = event.markets.create!(name: "Match Winner", market_type: "moneyline")
    moneyline.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    moneyline.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    spread = event.markets.create!(name: "Point Spread", market_type: "spread")
    spread_value = rand(3..10)
    spread.odds.create!(name: "#{event.home_team} -#{spread_value}", value: generate_decimal_odds, status: "active")
    spread.odds.create!(name: "#{event.away_team} +#{spread_value}", value: generate_decimal_odds, status: "active")

    total = event.markets.create!(name: "Total Points", market_type: "over_under")
    total_value = rand(180..230)
    total.odds.create!(name: "Over #{total_value}", value: generate_decimal_odds, status: "active")
    total.odds.create!(name: "Under #{total_value}", value: generate_decimal_odds, status: "active")

    case event.sport
    when "football"
      create_football_markets(event)
    when "basketball"
      create_basketball_markets(event)
    when "hockey"
      create_hockey_markets(event)
    when "baseball"
      create_baseball_markets(event)
    end
  end

  def self.create_football_markets(event)
    first_half = event.markets.create!(name: "1st Half Winner", market_type: "half")
    first_half.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    first_half.odds.create!(name: "Draw", value: generate_decimal_odds(2.5, 4.0), status: "active")
    first_half.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    btts = event.markets.create!(name: "Both Teams to Score", market_type: "btts")
    btts.odds.create!(name: "Yes", value: generate_decimal_odds, status: "active")
    btts.odds.create!(name: "No", value: generate_decimal_odds, status: "active")

    total_td = event.markets.create!(name: "Total Touchdowns", market_type: "over_under")
    td_value = rand(4..7)
    total_td.odds.create!(name: "Over #{td_value}.5", value: generate_decimal_odds, status: "active")
    total_td.odds.create!(name: "Under #{td_value}.5", value: generate_decimal_odds, status: "active")

    winning_margin = event.markets.create!(name: "Winning Margin", market_type: "margin")
    [ "1-6", "7-12", "13-18", "19+" ].each do |margin|
      winning_margin.odds.create!(name: margin, value: generate_decimal_odds(2.5, 6.0), status: "active")
    end
  end

  def self.create_basketball_markets(event)
    first_quarter = event.markets.create!(name: "1st Quarter Winner", market_type: "quarter")
    first_quarter.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    first_quarter.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    first_half = event.markets.create!(name: "1st Half Winner", market_type: "half")
    first_half.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    first_half.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    q1_total = event.markets.create!(name: "1st Quarter Total Points", market_type: "over_under")
    q1_value = rand(48..58)
    q1_total.odds.create!(name: "Over #{q1_value}.5", value: generate_decimal_odds, status: "active")
    q1_total.odds.create!(name: "Under #{q1_value}.5", value: generate_decimal_odds, status: "active")

    race_to = event.markets.create!(name: "Race to 20 Points", market_type: "race")
    race_to.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    race_to.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    winning_margin = event.markets.create!(name: "Winning Margin", market_type: "margin")
    [ "1-5", "6-10", "11-15", "16+" ].each do |margin|
      winning_margin.odds.create!(name: margin, value: generate_decimal_odds(2.5, 5.5), status: "active")
    end
  end

  def self.create_hockey_markets(event)
    first_period = event.markets.create!(name: "1st Period Winner", market_type: "period")
    first_period.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    first_period.odds.create!(name: "Draw", value: generate_decimal_odds(2.0, 3.5), status: "active")
    first_period.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    total_goals = event.markets.create!(name: "Total Goals", market_type: "over_under")
    goals_value = rand(5..7)
    total_goals.odds.create!(name: "Over #{goals_value}.5", value: generate_decimal_odds, status: "active")
    total_goals.odds.create!(name: "Under #{goals_value}.5", value: generate_decimal_odds, status: "active")

    btts = event.markets.create!(name: "Both Teams to Score", market_type: "btts")
    btts.odds.create!(name: "Yes", value: generate_decimal_odds(1.3, 2.0), status: "active")
    btts.odds.create!(name: "No", value: generate_decimal_odds(1.8, 4.0), status: "active")

    correct_score = event.markets.create!(name: "Correct Score", market_type: "correct_score")
    [ "2-1", "3-1", "3-2", "4-2", "2-2", "3-3" ].each do |score|
      correct_score.odds.create!(name: score, value: generate_decimal_odds(5.0, 12.0), status: "active")
    end
  end

  def self.create_baseball_markets(event)
    first_inning = event.markets.create!(name: "1st Inning Winner", market_type: "inning")
    first_inning.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    first_inning.odds.create!(name: "No Runs", value: generate_decimal_odds(1.8, 3.5), status: "active")
    first_inning.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    first_5_innings = event.markets.create!(name: "First 5 Innings Winner", market_type: "innings")
    first_5_innings.odds.create!(name: event.home_team, value: generate_decimal_odds, status: "active")
    first_5_innings.odds.create!(name: event.away_team, value: generate_decimal_odds, status: "active")

    total_runs = event.markets.create!(name: "Total Runs", market_type: "over_under")
    runs_value = rand(7..10)
    total_runs.odds.create!(name: "Over #{runs_value}.5", value: generate_decimal_odds, status: "active")
    total_runs.odds.create!(name: "Under #{runs_value}.5", value: generate_decimal_odds, status: "active")

    home_runs = event.markets.create!(name: "Total Home Runs", market_type: "over_under")
    hr_value = rand(2..4)
    home_runs.odds.create!(name: "Over #{hr_value}.5", value: generate_decimal_odds, status: "active")
    home_runs.odds.create!(name: "Under #{hr_value}.5", value: generate_decimal_odds, status: "active")

    winning_margin = event.markets.create!(name: "Winning Margin", market_type: "margin")
    [ "1 Run", "2 Runs", "3 Runs", "4+ Runs" ].each do |margin|
      winning_margin.odds.create!(name: margin, value: generate_decimal_odds(2.5, 6.0), status: "active")
    end
  end

  def self.generate_decimal_odds(min = 1.5, max = 5.0)
    (min + rand * (max - min)).round(2)
  end

  def self.update_live_odds
    Odd.active.find_each do |odd|
      next if odd.market.event.status == "finished"

      fluctuation = rand(-0.25..0.25)
      new_value = (odd.value * (1 + fluctuation)).round(2)
      new_value = [ [ new_value, 1.10 ].max, 15.0 ].min

      odd.update(value: new_value)
    end
  rescue => e
    Rails.logger.error "Failed to update live odds: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
  end

  def self.progress_live_events
    Event.live.find_each do |event|
      event.home_score += 1 if rand > 0.5
      event.away_score += 1 if rand > 0.5
      event.save!

      if event.start_time + 2.hours < Time.current
        finish_event(event)
      end
    end

    Event.where(status: "upcoming").where("start_time < ?", Time.current).find_each do |event|
      event.update!(status: "live")
      broadcast_event_to_live(event)
    end
  rescue => e
    Rails.logger.error "Failed to progress live events: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
  end

  def self.broadcast_event_to_live(event)
    Turbo::StreamsChannel.broadcast_append_to(
      "sports_updates",
      target: "live-events",
      partial: "home/event_card",
      locals: { event: event }
    )

    Turbo::StreamsChannel.broadcast_remove_to(
      "sports_updates",
      target: ActionView::RecordIdentifier.dom_id(event)
    )
  rescue => e
    Rails.logger.error "Failed to broadcast event to live (event #{event.id}): #{e.message}"
  end

  def self.finish_event(event)
    event.home_score ||= 0
    event.away_score ||= 0

    event.home_score += rand(0..3)
    event.away_score += rand(0..3)
    event.status = "finished"
    event.save!

    settle_bets_for_event(event)
    broadcast_event_finished(event)
  end

  def self.broadcast_event_finished(event)
    Turbo::StreamsChannel.broadcast_remove_to(
      "sports_updates",
      target: ActionView::RecordIdentifier.dom_id(event)
    )
  rescue => e
    Rails.logger.error "Failed to broadcast event finished (event #{event.id}): #{e.message}"
  end

  def self.settle_bets_for_event(event)
    event.markets.each do |market|
      winner = determine_winner(market, event)

      market.odds.each do |odd|
        odd.update!(status: "settled")

        odd.bets.pending.each do |bet|
          if odd == winner
            bet.update!(
              status: "won",
              payout: (bet.amount * odd.value).round(2)
            )
          else
            bet.update!(status: "lost", payout: 0)
          end
        end
      end
    end
  end

  def self.determine_winner(market, event)
    case market.market_type
    when "moneyline"
      if event.home_score > event.away_score
        market.odds.find_by(name: event.home_team)
      else
        market.odds.find_by(name: event.away_team)
      end
    when "over_under"
      total = event.home_score + event.away_score
      line = market.name.scan(/\d+/).first.to_i
      if total > line
        market.odds.find_by("name LIKE ?", "Over%")
      else
        market.odds.find_by("name LIKE ?", "Under%")
      end
    else
      market.odds.sample
    end
  end
end
