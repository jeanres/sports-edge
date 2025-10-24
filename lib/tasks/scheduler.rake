namespace :scheduler do
  desc "Run sports data updates every 5 seconds for live feed"
  task run_updates: :environment do
    puts "Starting live sports feed updates..."

    loop do
      UpdateSportsDataJob.perform_now
      puts "Updated at #{Time.current}"
      sleep 5
    end
  rescue Interrupt
    puts "\nStopping updates..."
  end
end
