# Agent Guidelines for SportsEdge

## Build/Test/Lint Commands
- **Run all tests**: `bin/rails test`
- **Run single test file**: `bin/rails test test/path/to/file_test.rb`
- **Run single test method**: `bin/rails test test/path/to/file_test.rb:LINE_NUMBER`
- **Lint**: `bundle exec rubocop` (fix with `bundle exec rubocop -a`)
- **Security audit**: `bundle exec bundler-audit check` and `bundle exec brakeman`

## Code Style & Conventions
- **Framework**: Rails 8.1, Ruby 3.4.6, Minitest for testing
- **Linter**: Follows rubocop-rails-omakase style guide (inherited in .rubocop.yml)
- **Imports**: Use standard Ruby requires, Rails autoloads models/controllers
- **Formatting**: 2-space indentation, use double quotes for strings, use array literal syntax `[ ]` with spaces
- **Types**: Use Rails validations and strong parameters, not explicit type annotations
- **Naming**: snake_case for files/methods/variables, CamelCase for classes, SCREAMING_SNAKE_CASE for constants
- **Error handling**: Use ActiveRecord transactions, rescue StandardError explicitly, use Rails logger
- **Models**: Use `has_many`, `belongs_to` associations with `dependent:` options, include validations and scopes
- **Controllers**: Skip CSRF for API endpoints with `skip_before_action :verify_authenticity_token`, use strong parameters
- **Database**: SQLite3, use migrations for schema changes, use `includes()` for eager loading to avoid N+1 queries

## Testing Conventions
- Test files in test/ directory mirror app/ structure with `_test.rb` suffix
- Use fixtures for test data (test/fixtures/*.yml)
- Tests run in parallel by default

## Action Cable & Live Updates
- **Adapter**: Uses `solid_cable` for development (configured in config/cable.yml)
- **Important**: Never use `async` adapter - it doesn't work across processes (scheduler runs separately from Rails server)
- **Broadcasts**: Use `Turbo::StreamsChannel.broadcast_*` methods to send updates
  - `broadcast_replace_to`: Replaces entire element by ID (use for standalone elements like odd buttons)
  - `broadcast_update_to`: Updates content inside element (use for text content like balance, scores)
  - `broadcast_append_to`: Appends element to container (use for adding events to live section)
  - `broadcast_remove_to`: Removes element from DOM (use for removing finished events)
- **Turbo Frames**: When targeting `turbo_frame_tag` elements, use `broadcast_update_to` not `broadcast_replace_to`
- **DOM IDs**: Use `ActionView::RecordIdentifier.dom_id(record)` to generate consistent IDs (e.g., `odd_1`, `event_134`)
- **Partials**: Add `id` attributes using `dom_id(record)` to enable JavaScript targeting
- **Subscriptions**: Use `<%= turbo_stream_from "channel_name" %>` in views to subscribe to channels
- **Message Cleanup**: Clean up old solid_cable_messages regularly to prevent database bloat
- **Scheduler**: Live updates triggered by `lib/tasks/scheduler.rake` running every 5 seconds via solid_queue

## Live Update Channels
- **`sports_updates`**: Broadcasts odds changes, score updates, event status changes (all users)
- **`user_{id}_notifications`**: Broadcasts bet settlement notifications (per user)
- **`user_{id}_balance`**: Broadcasts balance updates when bets settle (per user)

## Broadcast Triggers
- **User balance**: Updates after bet placement and settlement (via `after_update` callback in User model)
- **Odds values**: Update every 5 seconds for active odds (via UpdateSportsDataJob)
- **Scores**: Update every 5 seconds for live events (via UpdateSportsDataJob)
- **Event status**: Updates when events go live or finish (via SportsFeedService)
- **Bet settlements**: Broadcasts when events finish and bets are settled (via `after_update` callback in Bet model)

