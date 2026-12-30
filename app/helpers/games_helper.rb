module GamesHelper
  def score_percentage(score)
    return 0 if score.blank? || score.to_f <= 0

    ((score.to_f / 5.0) * 100).clamp(0, 100).round
  end

  def format_score(score, ratings_count)
    return "—" if ratings_count.to_i.zero?

    format("%.1f", score.to_f)
  end

  def active_filters?
    params[:q].present? ||
      params[:category].present? ||
      params[:players].present? ||
      params[:max_complexity].present? ||
      params[:max_luck].present? ||
      params[:max_playtime].present?
  end
end
