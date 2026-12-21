require "rails_helper"

RSpec.describe PracticeCatalog do
  it "keeps interview assignments in English with substantive case context" do
    described_class.cards.each do |id, card|
      expect(card.values.join(" ")).not_to match(/\p{Cyrillic}/)
      next if id.start_with?("b-")
      expect(card[:task].split.size).to be >= 40
      expect(card[:key].split.size).to be >= 25
      expect(card[:marks].size).to be >= 4
    end
    LessonCatalog.all.each do |lesson|
      expect(lesson.quiz.to_json).not_to match(/\p{Cyrillic}/)
    end
  end
end
