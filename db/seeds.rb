puts "Seeding database..."

puts "Creating demo user..."
user = User.find_or_create_by!(email: "demo@sportsedge.com") do |u|
  u.balance = 5000.0
end
puts "Created user: #{user.email} with balance $#{user.balance}"

puts "Generating upcoming events..."
SportsFeedService.generate_upcoming_events(count: 50)
puts "Created #{Event.count} events with markets and odds"

puts "Creating 5 live events..."
Event.limit(5).each do |event|
  event.update!(status: "live", home_score: rand(0..3), away_score: rand(0..3))
end
puts "Live events: #{Event.live.count}"

puts "Creating 10 finished events..."
Event.offset(5).limit(10).each do |event|
  event.update!(status: "finished", home_score: rand(0..5), away_score: rand(0..5))
end
puts "Finished events: #{Event.finished.count}"

puts "Database seeded successfully!"
puts "Demo user ID: #{user.id}"
puts "Total events: #{Event.count}"
puts "Total markets: #{Market.count}"
puts "Total odds: #{Odd.count}"
