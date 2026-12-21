class Attempt
  def self.all
    StudyStore.list("attempt/").map { |data| new(data) }
  end

  def self.record!(entry, version, token, rows)
    quiz = entry.quiz
    questions = quiz.fetch("questions")
    raise ArgumentError unless version == quiz["version"] && token.to_s.match?(/\A[\w-]{1,80}\z/)
    raise ArgumentError unless rows.is_a?(Array) && rows.size.between?(1, questions.size)

    results = rows.each_with_index.map do |choices, index|
      options = questions[index].fetch("options")
      raise ArgumentError unless choices.is_a?(Array) && choices.present? && choices.uniq == choices &&
        choices.all? { |i| i.is_a?(Integer) && i.between?(0, options.size - 1) }
      choices.sort == options.each_index.select { |i| options[i]["correct"] }
    end
    data = { "slug" => entry.id, "token" => token, "version" => version, "rows" => rows,
             "question_ids" => questions.first(rows.size).pluck("id"),
             "results" => results, "total" => questions.size, "time" => Time.current.iso8601(6) }
    key = "attempt/#{entry.id}/#{version}/#{token}"
    previous = StudyStore.get(key)
    raise ArgumentError if previous && rows.first(previous["rows"].size) != previous["rows"]
    StudyStore.put(key, data, condition: "json_array_length(body,'$.rows') < json_array_length(excluded.body,'$.rows')")
    new(data)
  end

  attr_reader :data

  def initialize(data)
    @data = data
  end

  def complete? = data["results"].size == data["total"]
  def score = data["results"].count(true)
  def slug = data["slug"]
  def due_on(streak = 1)
    Date.iso8601(data["time"]) + (score == data["total"] ? [1, 3, 7].fetch(streak - 1, 7) : 1)
  end
end
