require "rails_helper"

RSpec.describe "Workspace localization", type: :request do
  def switch_to(locale, from: "/study")
    post "/locale", params: { locale: locale }, headers: { "HTTP_REFERER" => "http://www.example.com#{from}" }
    expect(response.status).to eq(303)
    expect(response).to redirect_to(from)
  end

  it "keeps the language when signing out and rejects unknown values" do
    switch_to("ru")
    delete "/logout"
    post "/locale", params: { locale: "unknown" }
    expect(response.status).to eq(400)
    get "/login"
    expect(response.body).to include("Поведенческое интервью", "Войти", "Имя пользователя")
    expect(response.body).not_to include("Sign in", "My plan")
  end

  it "keeps one history across locales and shows translated session feedback" do
    slug = "00-databases-overview"
    post "/study/attempts", params: { slug:, token: "lang-test", version: 1, rows: [[0], [0], [0]] }, as: :json
    switch_to("ru", from: "/lessons/#{slug}")
    follow_redirect!
    expect(response.body).to include("Основы баз данных", "Вопрос 1 из 3", "Пройдено уроков")
    post "/study/cards/b-5", params: { answer: "My private story", marks: ["0"] }
    follow_redirect!
    expect(response.body).to include("Ответ сохранён", "My private story")
    switch_to("en")
    get "/study/cards/b-5"
    expect(response.body).to include("My private story")
    expect(Attempt.all.size).to eq(1)
  end

  it "renders the plan, admin panel and all practice questions in both languages" do
    %w[en ru].each do |locale|
      switch_to(locale)
      paths = %w[/study /behavioral /admin] + PracticeCatalog.cards.keys.map { |id| "/study/cards/#{id}" }
      paths.each do |path|
        get path
        expect(response.status).to eq(200), path
        page = Nokogiri::HTML(response.body)
        expect(page.at_css("html")["lang"]).to eq(locale)
        expect(page.css(".translation_missing")).to be_empty, "#{locale} #{path}"
        expect(page.at_css("h1").text.match?(/\p{Cyrillic}/)).to eq(locale == "ru"), path
        expect(page.css("#locale-picker option[selected]").first["value"]).to eq(locale)
      end
    end
  end
end

RSpec.describe "Course navigation", type: :request, anonymous: true do
  it "renders all 27 lessons, including every answer and explanation, in both languages" do
    %w[ru en].each do |locale|
      post "/locale", params: { locale: locale }
      lessons = I18n.with_locale(locale) { LessonCatalog.all }
      lessons.each do |lesson|
        get lesson_path(lesson.id)
        expect(response.status).to eq(200)
        doc = Nokogiri::HTML(response.body)
        expect(doc.at_css("h1").text).to eq(lesson.title)
        expect(doc.css(".translation_missing")).to be_empty
        expect(doc.at_css("article").text.match?(/\p{Cyrillic}/)).to eq(locale == "ru")
        expect(doc.css(".main-links a[aria-current=page]").map(&:text)).to eq([locale == "ru" ? "Курс" : "Course"])
        questions = I18n.with_locale(locale) { lesson.quiz["questions"] }
        expect(doc.css(".quiz-question").map(&:text)).to eq(questions.pluck("prompt"))
        options = questions.flat_map { |q| q["options"] }
        expect(doc.css(".answer-text").map(&:text)).to eq(options.pluck("text"))
        doc.css(".answer-explanation").zip(options).each do |node, option|
          expect(node.text).to include(option["explanation"])
        end
      end
    end
  end
end
