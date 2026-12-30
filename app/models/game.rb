class Game < ApplicationRecord
  CATEGORIES = [
    "Strategy",
    "Family",
    "Party",
    "Cooperative",
    "Deck-Building",
    "Abstract",
    "Thematic",
    "Eurogame",
    "Card Game",
    "Wargame"
  ].freeze

  RATING_CRITERIA = [
    {
      key: :luck,
      avg_column: :avg_luck,
      label: "Luck",
      short_label: "Luck",
      low_label: "1 · Pure Skill",
      high_label: "5 · Dice & Chance",
      description: "How much random chance or card/dice draws affect the outcome.",
      tone: "amber"
    },
    {
      key: :complexity,
      avg_column: :avg_complexity,
      label: "Complexity",
      short_label: "Complexity",
      low_label: "1 · Light & Easy",
      high_label: "5 · Heavy Rules",
      description: "How steep the ruleset and strategic decision-making feel.",
      tone: "indigo"
    },
    {
      key: :time_consumption,
      avg_column: :avg_time_consumption,
      label: "Time Consumption",
      short_label: "Time Feel",
      low_label: "1 · Quick Filler",
      high_label: "5 · Epic Marathon",
      description: "Perceived time commitment per game including setup and downtime.",
      tone: "teal"
    },
    {
      key: :replayability,
      avg_column: :avg_replayability,
      label: "Replayability",
      short_label: "Replayability",
      low_label: "1 · Samey",
      high_label: "5 · Endless Variety",
      description: "How fresh and varied the game stays across multiple sessions.",
      tone: "emerald"
    },
    {
      key: :player_interaction,
      avg_column: :avg_player_interaction,
      label: "Player Interaction",
      short_label: "Interaction",
      low_label: "1 · Solitaire",
      high_label: "5 · High Conflict/Co-op",
      description: "How directly players trade, block, negotiate, or team up.",
      tone: "rose"
    },
    {
      key: :fun_factor,
      avg_column: :avg_fun_factor,
      label: "Fun Factor",
      short_label: "Fun",
      low_label: "1 · Dry",
      high_label: "5 · Absolute Blast",
      description: "Overall enjoyment and table excitement.",
      tone: "violet"
    }
  ].freeze

  has_many :ratings, dependent: :destroy

  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 120 }
  validates :category, presence: true, length: { maximum: 50 }
  validates :min_players, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 99 }
  validates :max_players, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: :min_players, less_than_or_equal_to: 99 }
  validates :estimated_playtime_minutes, presence: true, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 1440 }
  validates :release_year, numericality: { only_integer: true, greater_than_or_equal_to: 1800, less_than_or_equal_to: ->(_) { Date.current.year + 2 } }, allow_nil: true

  scope :search, ->(query) {
    return all if query.blank?

    term = "%#{sanitize_sql_like(query.strip.downcase)}%"
    where(
      "LOWER(name) LIKE :term OR LOWER(COALESCE(designer, '')) LIKE :term OR LOWER(COALESCE(publisher, '')) LIKE :term OR LOWER(COALESCE(description, '')) LIKE :term",
      term: term
    )
  }

  scope :by_category, ->(category) {
    category.present? ? where(category: category) : all
  }

  scope :for_player_count, ->(count) {
    return all if count.blank?

    n = count.to_i
    n.positive? ? where("min_players <= ? AND max_players >= ?", n, n) : all
  }

  scope :max_complexity, ->(limit) {
    limit.present? ? where("ratings_count > 0 AND avg_complexity <= ?", limit.to_f) : all
  }

  scope :max_luck, ->(limit) {
    limit.present? ? where("ratings_count > 0 AND avg_luck <= ?", limit.to_f) : all
  }

  scope :max_playtime, ->(minutes) {
    minutes.present? ? where("estimated_playtime_minutes <= ?", minutes.to_i) : all
  }

  scope :sorted_by, ->(sort_key) {
    case sort_key
    when "overall"
      order(avg_overall: :desc, ratings_count: :desc, name: :asc)
    when "complexity_asc"
      order(avg_complexity: :asc, name: :asc)
    when "complexity_desc"
      order(avg_complexity: :desc, name: :asc)
    when "luck_asc"
      order(avg_luck: :asc, name: :asc)
    when "playtime_asc"
      order(estimated_playtime_minutes: :asc, name: :asc)
    when "most_rated"
      order(ratings_count: :desc, avg_fun_factor: :desc, name: :asc)
    when "name"
      order(name: :asc)
    when "newest"
      order(created_at: :desc)
    else
      order(avg_fun_factor: :desc, ratings_count: :desc, name: :asc)
    end
  }

  # Recomputes and persists all average criteria columns on the games table
  # directly from the associated ratings SQL rows.
  def recalculate_averages!
    count, luck, complexity, time_c, replay, interaction, fun = ratings.pick(
      Arel.sql("COUNT(*)"),
      Arel.sql("AVG(luck)"),
      Arel.sql("AVG(complexity)"),
      Arel.sql("AVG(time_consumption)"),
      Arel.sql("AVG(replayability)"),
      Arel.sql("AVG(player_interaction)"),
      Arel.sql("AVG(fun_factor)")
    )

    if count.to_i.zero?
      update_columns(
        ratings_count: 0,
        avg_luck: 0.0,
        avg_complexity: 0.0,
        avg_time_consumption: 0.0,
        avg_replayability: 0.0,
        avg_player_interaction: 0.0,
        avg_fun_factor: 0.0,
        avg_overall: 0.0,
        updated_at: Time.current
      )
    else
      fun_val = fun.to_f.round(2)
      replay_val = replay.to_f.round(2)
      overall = ((fun_val + replay_val) / 2.0).round(2)

      update_columns(
        ratings_count: count.to_i,
        avg_luck: luck.to_f.round(2),
        avg_complexity: complexity.to_f.round(2),
        avg_time_consumption: time_c.to_f.round(2),
        avg_replayability: replay_val,
        avg_player_interaction: interaction.to_f.round(2),
        avg_fun_factor: fun_val,
        avg_overall: overall,
        updated_at: Time.current
      )
    end
  end

  def player_range_label
    min_players == max_players ? "#{min_players} player#{'s' if min_players > 1}" : "#{min_players}–#{max_players} players"
  end
end
