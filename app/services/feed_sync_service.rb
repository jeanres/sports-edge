class FeedSyncService
  def initialize(feed)
    @feed = feed
  end

  def test_connection
    response = fetch_data
    { success: true, data: response }
  rescue StandardError => e
    { success: false, error: e.message }
  end

  def sync
    data = fetch_data
    return unless data.is_a?(Array)

    data.each do |item|
      process_event(item)
    end

    @feed.update(last_synced_at: Time.current)
  rescue StandardError => e
    Rails.logger.error("Feed sync error for feed #{@feed.id}: #{e.message}")
    raise
  end

  private

  def fetch_data
    url = @feed.api_url
    url += (url.include?("?") ? "&" : "?") + "apiKey=#{@feed.api_key}" if @feed.api_key.present?

    headers = @feed.headers.is_a?(Hash) ? @feed.headers : {}
    headers["Content-Type"] ||= "application/json"

    response = HTTP.headers(headers).get(url)
    JSON.parse(response.body)
  end

  def process_event(data)
    mappings = @feed.field_mappings || {}

    external_id = get_nested_value(data, mappings["external_id"])
    return unless external_id

    event = Event.find_or_initialize_by(external_id: external_id.to_s)

    event.assign_attributes(
      sport: get_nested_value(data, mappings["sport"]) || "unknown",
      home_team: get_nested_value(data, mappings["home_team"]),
      away_team: get_nested_value(data, mappings["away_team"]),
      start_time: parse_time(get_nested_value(data, mappings["start_time"])),
      status: event.new_record? ? "upcoming" : event.status
    )

    event.save!

    process_markets(event, data, mappings) if mappings["markets"].present?
  end

  def process_markets(event, data, mappings)
    markets_data = get_nested_value(data, mappings["markets"])
    return unless markets_data.is_a?(Array)

    markets_data.each do |market_data|
      market_name = get_nested_value(market_data, mappings["market_name"])
      next unless market_name

      market = event.markets.find_or_initialize_by(name: market_name)
      market.save!

      process_outcomes(market, market_data, mappings)
    end
  end

  def process_outcomes(market, market_data, mappings)
    outcomes_data = get_nested_value(market_data, mappings["outcomes"])
    return unless outcomes_data.is_a?(Array)

    outcomes_data.each do |outcome_data|
      outcome_name = get_nested_value(outcome_data, mappings["outcome_name"])
      price = get_nested_value(outcome_data, mappings["outcome_price"])

      next unless outcome_name && price

      odd = market.odds.find_or_initialize_by(name: outcome_name)
      odd.value = price.to_f
      odd.save!
    end
  end

  def get_nested_value(data, path)
    return nil if path.nil?

    path.to_s.split(".").reduce(data) do |obj, key|
      break nil if obj.nil?
      obj.is_a?(Hash) ? obj[key] || obj[key.to_sym] : nil
    end
  end

  def parse_time(time_string)
    return Time.current unless time_string

    Time.parse(time_string)
  rescue ArgumentError
    Time.current
  end
end
