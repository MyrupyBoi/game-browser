class CreateGames < ActiveRecord::Migration[7.2]
  def change
    create_table :games do |t|
      t.string :name, null: false
      t.string :category, null: false
      t.text :description
      t.integer :min_players, null: false, default: 1
      t.integer :max_players, null: false, default: 4
      t.integer :estimated_playtime_minutes, null: false, default: 30
      t.integer :release_year
      t.string :publisher
      t.string :designer
      t.integer :ratings_count, null: false, default: 0
      t.decimal :avg_luck, precision: 4, scale: 2, null: false, default: 0.0
      t.decimal :avg_complexity, precision: 4, scale: 2, null: false, default: 0.0
      t.decimal :avg_time_consumption, precision: 4, scale: 2, null: false, default: 0.0
      t.decimal :avg_replayability, precision: 4, scale: 2, null: false, default: 0.0
      t.decimal :avg_player_interaction, precision: 4, scale: 2, null: false, default: 0.0
      t.decimal :avg_fun_factor, precision: 4, scale: 2, null: false, default: 0.0
      t.decimal :avg_overall, precision: 4, scale: 2, null: false, default: 0.0

      t.timestamps
    end

    add_index :games, :name, unique: true
    add_index :games, :category
    add_index :games, :avg_fun_factor
    add_index :games, :avg_complexity
    add_index :games, :avg_luck
  end
end
