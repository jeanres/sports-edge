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
end
