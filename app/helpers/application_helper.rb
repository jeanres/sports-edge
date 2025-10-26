module ApplicationHelper
  include Pagy::Frontend

  def sport_icon(sport)
    icons = {
      "rugby" => "🏉",
      "football" => "🏈",
      "soccer" => "⚽",
      "basketball" => "🏀",
      "baseball" => "⚾",
      "tennis" => "🎾",
      "cricket" => "🏏",
      "hockey" => "🏒",
      "american_football" => "🏈",
      "golf" => "⛳",
      "boxing" => "🥊",
      "mma" => "🥋",
      "volleyball" => "🏐",
      "table_tennis" => "🏓",
      "badminton" => "🏸",
      "handball" => "🤾",
      "motorsport" => "🏎️",
      "cycling" => "🚴",
      "swimming" => "🏊",
      "athletics" => "🏃"
    }
    icons[sport.to_s.downcase] || "🏆"
  end

  def market_icon(market_type)
    icons = {
      "match_winner" => "🏆",
      "total_points" => "🎯",
      "points_spread" => "📊",
      "handicap" => "⚖️",
      "over_under" => "🔢",
      "first_half" => "⏱️",
      "second_half" => "⏰",
      "both_teams_score" => "⚽",
      "correct_score" => "🎲",
      "player_props" => "👤"
    }
    icons[market_type.to_s.downcase] || "💰"
  end
end
