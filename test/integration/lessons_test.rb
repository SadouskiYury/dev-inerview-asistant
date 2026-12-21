require "test_helper"

class LessonsTest < ActionDispatch::IntegrationTest
  test "root provides five modules, 27 lessons, and the first quiz" do
    get root_path
    assert_response :success
    assert_select "nav[aria-label='Course modules'] details", count: 5
    assert_select "nav[aria-label='Course modules'] a", count: 27
    assert_select "h1", "Database Fundamentals"
    assert_select "article h2", text: "Knowledge Check", count: 0
    assert_select "#practice .quiz-panel:not([hidden]) input[type=checkbox]", count: 3
    assert_select "#practice [data-quiz-target=summary][hidden]", count: 1
  end

  test "every lesson loads its content and quiz in Turbo" do
    LessonCatalog.all.each do |entry|
      get lesson_path(entry.id), headers: { "Turbo-Frame" => "workspace" }
      assert_response :success
      assert_select "turbo-frame#workspace h1", entry.title
      assert_select "article p", minimum: 1
      assert_select "#practice input[type=checkbox]", minimum: 3
      questions = entry.quiz.fetch("questions")
      assert_includes 3..5, questions.size
      questions.each do |question|
        options = question.fetch("options")
        assert options.any? { |option| option.fetch("correct") }
        assert options.any? { |option| !option.fetch("correct") }
      end
    end
  end

  test "legacy demo links redirect to the course" do
    get lesson_path("rails")
    assert_redirected_to lesson_path("20-rails-request-and-mvc")
  end

  test "unknown slug returns 404" do
    get lesson_path("missing")
    assert_response :not_found
  end
end
