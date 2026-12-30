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

ActiveRecord::Schema[7.2].define(version: 2026_12_30_210840) do
  create_table "games", force: :cascade do |t|
    t.string "name", null: false
    t.string "category", null: false
    t.text "description"
    t.integer "min_players", default: 1, null: false
    t.integer "max_players", default: 4, null: false
    t.integer "estimated_playtime_minutes", default: 30, null: false
    t.integer "release_year"
    t.string "publisher"
    t.string "designer"
    t.integer "ratings_count", default: 0, null: false
    t.decimal "avg_luck", precision: 4, scale: 2, default: "0.0", null: false
    t.decimal "avg_complexity", precision: 4, scale: 2, default: "0.0", null: false
    t.decimal "avg_time_consumption", precision: 4, scale: 2, default: "0.0", null: false
    t.decimal "avg_replayability", precision: 4, scale: 2, default: "0.0", null: false
    t.decimal "avg_player_interaction", precision: 4, scale: 2, default: "0.0", null: false
    t.decimal "avg_fun_factor", precision: 4, scale: 2, default: "0.0", null: false
    t.decimal "avg_overall", precision: 4, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["avg_complexity"], name: "index_games_on_avg_complexity"
    t.index ["avg_fun_factor"], name: "index_games_on_avg_fun_factor"
    t.index ["avg_luck"], name: "index_games_on_avg_luck"
    t.index ["category"], name: "index_games_on_category"
    t.index ["name"], name: "index_games_on_name", unique: true
  end

  create_table "ratings", force: :cascade do |t|
    t.integer "game_id", null: false
    t.string "reviewer_name", default: "Anonymous Player", null: false
    t.integer "luck", null: false
    t.integer "complexity", null: false
    t.integer "time_consumption", null: false
    t.integer "replayability", null: false
    t.integer "player_interaction", null: false
    t.integer "fun_factor", null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "created_at"], name: "index_ratings_on_game_id_and_created_at"
    t.index ["game_id"], name: "index_ratings_on_game_id"
  end

  add_foreign_key "ratings", "games"
end
