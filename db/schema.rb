# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_10_24_104624) do
  create_table "bet_slip_items", force: :cascade do |t|
    t.integer "bet_slip_id", null: false
    t.datetime "created_at", null: false
    t.integer "odd_id", null: false
    t.decimal "odd_value", precision: 10, scale: 2
    t.decimal "stake", precision: 10, scale: 2, default: "0.0"
    t.datetime "updated_at", null: false
    t.index ["bet_slip_id", "odd_id"], name: "index_bet_slip_items_on_bet_slip_id_and_odd_id", unique: true
    t.index ["bet_slip_id"], name: "index_bet_slip_items_on_bet_slip_id"
    t.index ["odd_id"], name: "index_bet_slip_items_on_odd_id"
  end

  create_table "bet_slips", force: :cascade do |t|
    t.string "bet_type", default: "single"
    t.datetime "created_at", null: false
    t.decimal "potential_payout", precision: 10, scale: 2, default: "0.0"
    t.string "status", default: "active"
    t.decimal "total_odds", precision: 10, scale: 2, default: "1.0"
    t.decimal "total_stake", precision: 10, scale: 2, default: "0.0"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["status"], name: "index_bet_slips_on_status"
    t.index ["user_id", "status"], name: "index_bet_slips_on_user_id_and_status"
    t.index ["user_id"], name: "index_bet_slips_on_user_id"
  end

  create_table "bets", force: :cascade do |t|
    t.decimal "amount"
    t.datetime "created_at", null: false
    t.integer "odd_id", null: false
    t.decimal "payout"
    t.string "status"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["odd_id"], name: "index_bets_on_odd_id"
    t.index ["user_id"], name: "index_bets_on_user_id"
  end

  create_table "events", force: :cascade do |t|
    t.integer "away_score"
    t.string "away_team"
    t.datetime "created_at", null: false
    t.string "external_id"
    t.integer "home_score"
    t.string "home_team"
    t.string "sport"
    t.datetime "start_time"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_events_on_external_id"
  end

  create_table "feeds", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "api_key"
    t.string "api_url", null: false
    t.datetime "created_at", null: false
    t.json "field_mappings"
    t.json "headers"
    t.datetime "last_synced_at"
    t.string "name", null: false
    t.integer "sync_frequency", default: 300
    t.datetime "updated_at", null: false
  end

  create_table "markets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "event_id", null: false
    t.string "market_type"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_markets_on_event_id"
  end

  create_table "odds", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "market_id", null: false
    t.string "name"
    t.string "status"
    t.datetime "updated_at", null: false
    t.decimal "value"
    t.index ["market_id"], name: "index_odds_on_market_id"
  end

  create_table "promotions", force: :cascade do |t|
    t.boolean "active"
    t.decimal "bonus_amount"
    t.integer "bonus_percentage"
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "end_date"
    t.decimal "max_bonus"
    t.decimal "min_deposit"
    t.string "promotion_type"
    t.datetime "start_date"
    t.string "title"
    t.datetime "updated_at", null: false
  end

  create_table "transactions", force: :cascade do |t|
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.boolean "bonus", default: false, null: false
    t.datetime "created_at", null: false
    t.text "notes"
    t.string "reference_number"
    t.string "status", default: "pending", null: false
    t.string "transaction_type", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["status"], name: "index_transactions_on_status"
    t.index ["transaction_type"], name: "index_transactions_on_transaction_type"
    t.index ["user_id"], name: "index_transactions_on_user_id"
  end

  create_table "user_promotions", force: :cascade do |t|
    t.decimal "bonus_received"
    t.datetime "claimed_at"
    t.datetime "created_at", null: false
    t.decimal "deposit_amount"
    t.integer "promotion_id", null: false
    t.string "status"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["promotion_id"], name: "index_user_promotions_on_promotion_id"
    t.index ["user_id"], name: "index_user_promotions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.decimal "balance"
    t.datetime "created_at", null: false
    t.decimal "daily_bet_limit"
    t.decimal "daily_loss_limit"
    t.string "email"
    t.datetime "last_session_start"
    t.decimal "monthly_bet_limit"
    t.decimal "monthly_loss_limit"
    t.integer "session_time_limit"
    t.datetime "updated_at", null: false
    t.decimal "weekly_bet_limit"
    t.decimal "weekly_loss_limit"
  end

  add_foreign_key "bet_slip_items", "bet_slips"
  add_foreign_key "bet_slip_items", "odds"
  add_foreign_key "bet_slips", "users"
  add_foreign_key "bets", "odds"
  add_foreign_key "bets", "users"
  add_foreign_key "markets", "events"
  add_foreign_key "odds", "markets"
  add_foreign_key "transactions", "users"
  add_foreign_key "user_promotions", "promotions"
  add_foreign_key "user_promotions", "users"
end
