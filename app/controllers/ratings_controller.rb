class RatingsController < ApplicationController
  before_action :set_game

  def create
    @rating = @game.ratings.build(rating_params)
    if @rating.save
      redirect_to @game, notice: "Thanks! Your review for #{@game.name} has been saved."
    else
      @ratings = @game.ratings.where.not(id: nil).order(created_at: :desc)
      render "games/show", status: :unprocessable_entity
    end
  end

  def destroy
    @rating = @game.ratings.find(params[:id])
    @rating.destroy
    redirect_to @game, notice: "Review deleted and game averages updated."
  end

  private

  def set_game
    @game = Game.find(params[:game_id])
  end

  def rating_params
    params.require(:rating).permit(
      :reviewer_name,
      :luck,
      :complexity,
      :time_consumption,
      :replayability,
      :player_interaction,
      :fun_factor,
      :comment
    )
  end
end
