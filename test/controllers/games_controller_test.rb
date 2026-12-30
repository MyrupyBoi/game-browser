require "test_helper"

class GamesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @game = Game.create!(
      name: "7 Wonders",
      category: "Card Game",
      min_players: 3,
      max_players: 7,
      estimated_playtime_minutes: 30,
      designer: "Antoine Bauza"
    )
    @game.ratings.create!(
      reviewer_name: "Tester",
      luck: 2,
      complexity: 2,
      time_consumption: 1,
      replayability: 5,
      player_interaction: 3,
      fun_factor: 5
    )
  end

  test "should get index and filter games" do
    get games_url
    assert_response :success
    assert_match "7 Wonders", response.body

    get games_url, params: { q: "Wonders", category: "Card Game", players: 5, sort: "fun" }
    assert_response :success
    assert_match "7 Wonders", response.body

    get games_url, params: { q: "NonExistentBoardGameXYZ" }
    assert_response :success
    assert_match "No board games match your filters", response.body
  end

  test "should get random game" do
    get random_games_url
    assert_redirected_to game_url(@game)
  end

  test "should show game" do
    get game_url(@game)
    assert_response :success
    assert_match "7 Wonders", response.body
    assert_match "Community Profile", response.body
  end

  test "should create, update, and destroy game" do
    assert_difference("Game.count", 1) do
      post games_url, params: {
        game: {
          name: "Heat: Pedal to the Metal",
          category: "Strategy",
          min_players: 1,
          max_players: 6,
          estimated_playtime_minutes: 60,
          release_year: 2022
        }
      }
    end
    created = Game.find_by!(name: "Heat: Pedal to the Metal")
    assert_redirected_to game_url(created)

    patch game_url(created), params: { game: { estimated_playtime_minutes: 55 } }
    assert_redirected_to game_url(created)
    assert_equal 55, created.reload.estimated_playtime_minutes

    assert_difference("Game.count", -1) do
      delete game_url(created)
    end
    assert_redirected_to games_url
  end

  test "invalid game creation returns unprocessable_entity" do
    assert_no_difference("Game.count") do
      post games_url, params: { game: { name: "", category: "" } }
    end
    assert_response :unprocessable_entity
  end
end
