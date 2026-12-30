require "test_helper"

class RatingTest < ActiveSupport::TestCase
  setup do
    @game = Game.create!(
      name: "Cascadia",
      category: "Family",
      min_players: 1,
      max_players: 4,
      estimated_playtime_minutes: 40
    )
  end

  test "defaults blank reviewer_name to Anonymous Player" do
    rating = @game.ratings.create!(
      reviewer_name: "   ",
      luck: 2,
      complexity: 2,
      time_consumption: 2,
      replayability: 4,
      player_interaction: 2,
      fun_factor: 5
    )
    assert_equal "Anonymous Player", rating.reviewer_name
  end

  test "rejects scores outside 1..5" do
    rating = @game.ratings.build(
      luck: 6,
      complexity: 0,
      time_consumption: 3,
      replayability: 3,
      player_interaction: 3,
      fun_factor: 3
    )
    assert_not rating.valid?
    assert rating.errors[:luck].any?
    assert rating.errors[:complexity].any?
  end
end
