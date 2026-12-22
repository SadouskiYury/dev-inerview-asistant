require "rails_helper"

RSpec.describe LessonCatalog, "localized course" do
  def course_in(locale)
    I18n.with_locale(locale) do
      described_class.all.to_h do |lesson|
        expect(lesson.reading).to be_present
        expect(lesson.reading.match?(/\p{Cyrillic}/)).to eq(locale == :ru), lesson.id
        [lesson.id, lesson.quiz]
      end
    end
  end

  it "keeps all 82 quiz questions, choices and scores aligned across 27 lessons" do
    en = course_in(:en)
    ru = course_in(:ru)
    expect(ru.size).to eq(27)
    expect(ru.keys).to eq(en.keys)
    expect(ru.values.flat_map { |q| q["questions"].pluck("id") }.sort).to eq(described_class::TRANSLATIONS.keys.sort)
    en.each do |id, source|
      target = ru.fetch(id)
      expect(target["version"]).to eq(source["version"])
      expect(target["questions"].pluck("id")).to eq(source["questions"].pluck("id"))
      source["questions"].zip(target["questions"]).each do |original, translation|
        expect(translation["prompt"]).to match(/\p{Cyrillic}/), original["id"]
        expect(translation["options"].pluck("correct")).to eq(original["options"].pluck("correct"))
        expect(translation["options"].pluck("explanation")).to all(match(/\p{Cyrillic}/))
      end
    end
  end

  it "keeps established engineering names in Russian lessons" do
    I18n.with_locale(:ru) do
      text = described_class.all.map(&:reading).join(" ")
      expect(text).to include("SOLID", "ACID", "CAP", "MVCC", "RBAC", "KISS")
    end
  end

  it "keeps the same UI keys and interpolation variables" do
    %w[course workspace].each do |file|
      en, ru = %w[en ru].map do |lang|
        data = YAML.safe_load_file(Rails.root.join("config/locales/#{file}.#{lang}.yml")).fetch(lang)
        data.transform_values do |group|
          group.deep_transform_values { |v| v.to_s.scan(/\{\w+\}/).sort }
        end
      end
      expect(ru).to eq(en)
    end
  end
end
