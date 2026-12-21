require "rails_helper"

RSpec.describe Attempt do
  let(:entry) { LessonCatalog.all.first }
  let(:answers) { entry.quiz["questions"].map { |q| q["options"].each_index.select { |i| q["options"][i]["correct"] } } }
  def submit(rows, token = "first", version = entry.quiz["version"])
    Attempt.record!(entry, version, token, rows)
  end

  it "scores exact sets once and preserves the last completed result during a retry" do
    2.times { submit(answers) }
    expect(Attempt.all.size).to eq(1)
    submit([[0]], "retry")
    expect(StudyReport.new([entry]).score).to eq(100)
    submit([[0]] * answers.length, "second")
    expect(StudyReport.new([entry]).score).to be < 100
  end

  it "rejects stale versions and invalid choices" do
    [[], [[999]], [[0,0]], [[-1]]].each do |rows|
      expect { submit(rows) }.to raise_error(ArgumentError)
    end
    expect { submit(answers, "old", -1) }.to raise_error(ArgumentError)
  end

  it "schedules successful reviews and ignores obsolete versions" do
    submit(answers)
    expect(Attempt.all.first.due_on).to eq(Date.current + 1)
    updated = double(id: entry.id, quiz: entry.quiz.merge("version" => 999))
    expect(StudyReport.new([updated]).score).to be_nil
  end
end
