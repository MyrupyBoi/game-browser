class CreateRatings < ActiveRecord::Migration[7.2]
  def change
    create_table :ratings do |t|
      t.references :game, null: false, foreign_key: true
      t.string :reviewer_name, null: false, default: "Anonymous Player"
      t.integer :luck, null: false
      t.integer :complexity, null: false
      t.integer :time_consumption, null: false
      t.integer :replayability, null: false
      t.integer :player_interaction, null: false
      t.integer :fun_factor, null: false
      t.text :comment

      t.timestamps
    end

    add_index :ratings, [:game_id, :created_at]
  end
end
