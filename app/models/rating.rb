class Rating < ApplicationRecord
  SCORE_RANGE = (1..5).freeze

  belongs_to :game

  validates :reviewer_name, presence: true, length: { maximum: 60 }
  validates :luck, :complexity, :time_consumption, :replayability, :player_interaction, :fun_factor,
            presence: true,
            numericality: { only_integer: true, in: SCORE_RANGE }
  validates :comment, length: { maximum: 1000 }

  before_validation :normalize_reviewer_name
  after_commit :refresh_game_averages

  private

  def normalize_reviewer_name
    self.reviewer_name = reviewer_name.to_s.strip.presence || "Anonymous Player"
  end

  def refresh_game_averages
    game.recalculate_averages! if game.present? && !game.destroyed?
  end
end
