require "test_helper"

class RatingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @game = Game.create!(
      name: "Patchwork",
      category: "Abstract",
      min_players: 2,
      max_players: 2,
      estimated_playtime_minutes: 30
    )
  end

  test "should create rating and update game averages" do
    assert_difference("Rating.count", 1) do
      post game_ratings_url(@game), params: {
        rating: {
          reviewer_name: "Sam",
          luck: 1,
          complexity: 2,
          time_consumption: 1,
          replayability: 4,
          player_interaction: 3,
          fun_factor: 5,
          comment: "Tight two-player puzzle!"
        }
      }
    end

    assert_redirected_to game_url(@game)
    @game.reload
    assert_equal 1, @game.ratings_count
    assert_in_delta 5.0, @game.avg_fun_factor.to_f, 0.01
    assert_in_delta 1.0, @game.avg_luck.to_f, 0.01
  end

  test "invalid rating renders game show with unprocessable_entity" do
    assert_no_difference("Rating.count") do
      post game_ratings_url(@game), params: {
        rating: {
          reviewer_name: "Sam",
          luck: nil,
          complexity: 2
        }
      }
    end
    assert_response :unprocessable_entity
  end

  test "should destroy rating and recalculate averages" do
    rating = @game.ratings.create!(
      reviewer_name: "Sam",
      luck: 2,
      complexity: 2,
      time_consumption: 2,
      replayability: 4,
      player_interaction: 3,
      fun_factor: 5
    )

    assert_difference("Rating.count", -1) do
      delete game_rating_url(@game, rating)
    end

    assert_redirected_to game_url(@game)
    assert_equal 0, @game.reload.ratings_count
  end
end
