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

      event = Event.create!(
        sport: sport,
        home_team: teams[0],
        away_team: teams[1],
        start_time: (i * 2).hours.from_now + rand(1..60).minutes,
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
  end

  def self.generate_decimal_odds
    (1.5 + rand * 3.5).round(2)
  end

  def self.update_live_odds
    Odd.active.find_each do |odd|
      next if odd.market.event.status == "finished"

      fluctuation = rand(-0.15..0.15)
      new_value = (odd.value * (1 + fluctuation)).round(2)
      new_value = [ new_value, 1.01 ].max

      odd.update(value: new_value)
    end
  end

  def self.progress_live_events
    Event.live.find_each do |event|
      if rand > 0.7
        event.home_score += 1 if rand > 0.5
        event.away_score += 1 if rand > 0.5
        event.save!
      end

      if event.created_at < 2.hours.ago
        finish_event(event)
      end
    end

    Event.upcoming.where("start_time <= ?", Time.current).find_each do |event|
      event.update!(status: "live")
    end
  end

  def self.finish_event(event)
    event.home_score ||= 0
    event.away_score ||= 0

    event.home_score += rand(0..3)
    event.away_score += rand(0..3)
    event.status = "finished"
    event.save!

    settle_bets_for_event(event)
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
