require "kramdown"

class LessonsController < ApplicationController
  LEGACY_IDS = {
    "transactions" => "01-locking-and-idempotency",
    "distributed" => "06-cap-acid-base",
    "rails" => "20-rails-request-and-mvc",
    "api" => "09-api-contracts"
  }.freeze

  def show
    if (canonical = LEGACY_IDS[params[:id]])
      return redirect_to lesson_path(canonical)
    end

    @lessons = LessonCatalog.all
    @index = params[:id] ? @lessons.index { |entry| entry.id == params[:id] } : 0
    return head :not_found unless @index

    @lesson = @lessons.fetch(@index)
    @quiz = @lesson.quiz
    @modules = @lessons.group_by(&:module_name)
    @progress = @lessons.to_h do |entry|
      data = entry == @lesson ? @quiz : entry.quiz
      [entry.id, { key: entry.progress_key(data), total: data.fetch("questions").size }]
    end
    if current_account
      current = Attempt.all.select do |attempt|
        key = "interview-prep:#{attempt.slug}:#{attempt.data["version"]}"
        @progress.dig(attempt.slug, :key) == key
      end
      @saved = current.sort_by { |a| a.data["time"] }.index_by(&:slug).transform_values(&:data)
    end
    unless owner?
      scope = current_account&.fetch("login") || "guest"
      @progress.each_value { |item| item[:key] = "#{scope}-#{item[:key]}" }
    end
    @html = Kramdown::Document.new(@lesson.reading).to_html
  end
end
