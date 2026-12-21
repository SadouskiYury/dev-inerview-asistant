class StudyReport
  attr_reader :history, :latest, :entries, :due, :pending

  def initialize(entries, attempts = Attempt.all)
    @entries = entries.index_by(&:id)
    @history = attempts.select { |a| @entries.key?(a.slug) }.sort_by { |a| a.data["time"] }
    @quizzes = @entries.transform_values(&:quiz)
    current = @history.select { |a| a.data["version"] == @quizzes[a.slug]["version"] }
    @pending = current.index_by(&:slug).reject { |_, a| a.complete? }
    @latest = current.select(&:complete?).index_by(&:slug)
    @due = @latest.transform_values do |last|
      streak = current.reverse.select { |a| a.slug == last.slug && a.complete? }
                      .take_while { |a| a.data["results"].all? }.size
      last.due_on(streak)
    end
  end

  def correct = latest.values.sum(&:score)
  def total = latest.values.sum { |a| a.data["total"] }
  def score = total.positive? ? (100.0 * correct / total).round(1) : nil

  def mistakes(attempt)
    @quizzes[attempt.slug]["questions"].each_with_index.filter_map do |question, index|
      question unless attempt.data["results"][index]
    end
  end

  def priorities
    errors = latest.values.flat_map { |a| mistakes(a) }.uniq { |q| q["id"] }.pluck("skill").tally
    latest.values.select { |a| !a.data["results"].all? || due[a.slug] <= Date.current }
          .sort_by do |a|
      frequency = mistakes(a).map { |q| errors[q["skill"]] }.max || 0
      [-frequency, due[a.slug], a.score - a.data["total"]]
    end.first(3)
  end
end
