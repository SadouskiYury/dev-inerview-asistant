require "rails_helper"

RSpec.describe "Study workflows", type: :request do
  def flag(key)
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with(key).and_return("1")
  end

  it "saves ordered items, optional coverage and retains attempts after removing a lesson" do
    entry = LessonCatalog.all.first
    post "/study", params: { goal: "Ruby", date: "2027-01-01", days: ["1"], target: 75,
                             order: { entry.id => "2", "b-5" => "1" }, optional: { "b-5" => "1" } }
    expect(StudyStore.get("plan")["items"].pluck("id")).to eq(["b-5", entry.id])
    params = { slug: entry.id, version: entry.quiz["version"], token: "trial", rows: [[0], [0], [0]], score: 100 }
    2.times { post "/study/attempts", params: params, as: :json }
    expect(response.parsed_body).to include(false)
    get "/study"
    expect(response.body).to include("Required tasks · 1 of 1", "What to review")
    post "/study", params: { goal: "Go", target: 90 }
    expect(Attempt.all.size).to eq(1)
    post "/study/attempts", params: params.merge(version: -1), as: :json
    expect(response.status).to eq(422)
  end

  it "previews and confirms a synthetic document, escaping private text" do
    Tempfile.create(["stories", ".docx"]) do |file|
      Zip::OutputStream.open(file.path) do |zip|
        zip.put_next_entry("word/document.xml")
        zip.write("<doc>" + (1..23).map { |i| "<p><t>#{i}. Question</t></p><p><t>private &lt;script&gt;</t></p>" }.join + "</doc>")
      end
      post "/study/import", params: { document: Rack::Test::UploadedFile.new(file.path, "application/zip") }
      expect(response.body).to include("Review 23 personal answers")
      expect(StudyStore.get("personal")).to be_nil
      post "/locale", params: { locale: "ru" }
      get "/study/import"
      expect(response.body).to include("Проверить 23 личных ответа")
      post "/locale", params: { locale: "en" }
      token = StudyStore.get("draft")["token"]
      post "/study/confirm", params: { token:, save: "yes" }
      get "/study/cards/b-1"
      expect(response.body).to include("private &lt;script&gt;")
      expect(StudyStore.get("draft")).to be_nil
      expect(PracticeCatalog.cards["b-1"][:key]).not_to include("private")
    end
  end

  it "requires consent and limits follow-ups to two, with a fallback when offline" do
    flag("BEHAVIORAL_LIVE")
    get "/study/cards/b-20"
    expect(response.body).to include("Send reply to model")
    params = { id: "b-20", reply: "Ask about risk" }
    post "/study/live", params:, as: :json
    expect(response.status).to eq(403)
    allow(Net::HTTP).to receive(:new).and_raise(Errno::ECONNREFUSED)
    2.times do |turn|
      post "/study/live", params: params.merge(consent: true), as: :json
      expect(response.parsed_body["question"]).to eq(I18n.t("messages.followups")[turn])
    end
    post "/study/live", params: params.merge(consent: true), as: :json
    expect(response.status).to eq(429)
  end

  it "saves, plays and deletes an opt-in recording independently of live chat" do
    post "/study/audio/b-2"
    expect(response.status).to eq(403)
    flag("BEHAVIORAL_RECORDING")
    Tempfile.create(["example", ".webm"]) do |file|
      file.write("audio bytes")
      file.flush
      post "/study/audio/b-2", params: { recording: Rack::Test::UploadedFile.new(file.path, "audio/webm"), transcript: "My notes" }
      expect(response.status).to eq(201)
      get "/study/audio/b-2"
      expect(response.body).to eq("audio bytes")
      get "/study/cards/b-2"
      expect(response.body).to include("My notes")
      expect(response.body).not_to include("Send reply to model")
      delete "/study/audio/b-2"
      expect(StudyStore.get("audio/b-2")).to be_nil
    end
  end
end
