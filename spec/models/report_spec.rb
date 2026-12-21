require "rails_helper"

RSpec.describe StudyReport do
  let(:entries) { LessonCatalog.all }
  it "requires unique, tagged questions throughout the course" do
    questions = entries.flat_map { |e| e.quiz["questions"] }
    expect(questions.pluck("id").uniq.size).to eq(82)
    expect(questions).to all(include("skill", "id"))
  end

  it "weights by questions and puts repeated skill errors first" do
    attempts = [entries.first, entries.detect { |e| e.id == "22-networking" }].map.with_index do |entry, i|
      Attempt.new("slug" => entry.id, "total" => i + 3, "version" => entry.quiz["version"],
                  "results" => i.zero? ? [false,true,false] : [true,true,false,true], "time" => Time.current.iso8601)
    end
    report = StudyReport.new(entries, attempts)
    expect(report.score).to eq(57.1)
    expect(report.priorities.first.slug).to eq(entries.first.id)
    expect(report.mistakes(attempts.first).pluck("skill")).to eq(%w[OLAP OLAP])
  end

  it "advances success intervals to three and seven days" do
    entry = entries.first
    rows = entry.quiz["questions"].map { |q| q["options"].each_index.select { |i| q["options"][i]["correct"] } }
    [1,3,7].each_with_index do |days,i|
      Attempt.record!(entry, entry.quiz["version"], i.to_s, rows)
      expect(StudyReport.new([entry]).due[entry.id]).to eq(Date.current + days)
    end
  end
end
