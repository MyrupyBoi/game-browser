class GamesController < ApplicationController
  before_action :set_game, only: [:show, :edit, :update, :destroy]

  def index
    @games = filtered_games.sorted_by(params[:sort])
    @categories = (Game::CATEGORIES + Game.distinct.pluck(:category)).uniq.sort
    @total_games = Game.count
    @total_ratings = Rating.count
  end

  def random
    game = filtered_games.order(Arel.sql("RANDOM()")).first || Game.order(Arel.sql("RANDOM()")).first
    if game
      redirect_to game, notice: "Random tabletop pick: #{game.name}!"
    else
      redirect_to games_path, alert: "No board games in the catalog yet. Add one first!"
    end
  end

  def show
    @ratings = @game.ratings.order(created_at: :desc)
    @rating = @game.ratings.build
  end

  def new
    @game = Game.new(min_players: 2, max_players: 4, estimated_playtime_minutes: 45)
  end

  def create
    @game = Game.new(game_params)
    if @game.save
      redirect_to @game, notice: "#{@game.name} was added to the catalog."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @game.update(game_params)
      redirect_to @game, notice: "#{@game.name} was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    name = @game.name
    @game.destroy
    redirect_to games_path, notice: "#{name} was removed from the catalog."
  end

  private

  def set_game
    @game = Game.find(params[:id])
  end

  def filtered_games
    Game
      .search(params[:q])
      .by_category(params[:category])
      .for_player_count(params[:players])
      .max_complexity(params[:max_complexity])
      .max_luck(params[:max_luck])
      .max_playtime(params[:max_playtime])
  end

  def game_params
    params.require(:game).permit(
      :name,
      :category,
      :description,
      :min_players,
      :max_players,
      :estimated_playtime_minutes,
      :release_year,
      :publisher,
      :designer
    )
  end
end
