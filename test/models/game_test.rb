require "test_helper"

class GameTest < ActiveSupport::TestCase
  test "valid game saves successfully" do
    game = Game.new(
      name: "Splendor",
      category: "Family",
      min_players: 2,
      max_players: 4,
      estimated_playtime_minutes: 30,
      release_year: 2014
    )
    assert game.valid?
    assert game.save
  end

  test "invalid when max_players is less than min_players" do
    game = Game.new(
      name: "Broken Game",
      category: "Strategy",
      min_players: 4,
      max_players: 2,
      estimated_playtime_minutes: 30
    )
    assert_not game.valid?
    assert_includes game.errors[:max_players], "must be greater than or equal to 4"
  end

  test "recalculate_averages! updates SQL columns accurately and resets on destroy" do
    game = Game.create!(
      name: "Spirit Island",
      category: "Cooperative",
      min_players: 1,
      max_players: 4,
      estimated_playtime_minutes: 105
    )

    r1 = game.ratings.create!(
      reviewer_name: "Alice",
      luck: 1,
      complexity: 5,
      time_consumption: 4,
      replayability: 5,
      player_interaction: 5,
      fun_factor: 5
    )
    r2 = game.ratings.create!(
      reviewer_name: "Bob",
      luck: 3,
      complexity: 4,
      time_consumption: 4,
      replayability: 5,
      player_interaction: 4,
      fun_factor: 4
    )

    game.reload
    assert_equal 2, game.ratings_count
    assert_in_delta 2.0, game.avg_luck.to_f, 0.01
    assert_in_delta 4.5, game.avg_complexity.to_f, 0.01
    assert_in_delta 4.0, game.avg_time_consumption.to_f, 0.01
    assert_in_delta 5.0, game.avg_replayability.to_f, 0.01
    assert_in_delta 4.5, game.avg_player_interaction.to_f, 0.01
    assert_in_delta 4.5, game.avg_fun_factor.to_f, 0.01
    assert_in_delta 4.75, game.avg_overall.to_f, 0.01

    r1.destroy!
    r2.destroy!
    game.reload
    assert_equal 0, game.ratings_count
    assert_equal 0.0, game.avg_fun_factor.to_f
  end

  test "search and filter scopes narrow results properly" do
    light = Game.create!(name: "Sushi Go", category: "Card Game", min_players: 2, max_players: 5, estimated_playtime_minutes: 15, designer: "Phil Walker-Harding")
    light.ratings.create!(luck: 3, complexity: 1, time_consumption: 1, replayability: 4, player_interaction: 3, fun_factor: 4)

    heavy = Game.create!(name: "Dune Imperium", category: "Strategy", min_players: 1, max_players: 4, estimated_playtime_minutes: 120, designer: "Paul Dennen")
    heavy.ratings.create!(luck: 2, complexity: 4, time_consumption: 4, replayability: 5, player_interaction: 4, fun_factor: 5)

    assert_equal [light], Game.search("sushi").to_a
    assert_equal [heavy], Game.by_category("Strategy").where(id: [light.id, heavy.id]).to_a
    assert_equal [light], Game.for_player_count(5).where(id: [light.id, heavy.id]).to_a
    assert_equal [light], Game.max_complexity(2.0).where(id: [light.id, heavy.id]).to_a
    assert_equal [light], Game.max_playtime(30).where(id: [light.id, heavy.id]).to_a
  end
end
