require "test_helper"
require_relative "../support/chrome_storage_reset"

class QuizTest < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome

  test "questions advance without feedback and the final review survives reload" do
    visit root_path
    click_link "Relational Data Modeling"
    assert_current_path lesson_path("03-sql-ranking")
    click_link "Database Fundamentals"
    assert_current_path lesson_path("00-databases-overview")

    click_button "Submit and continue"
    assert_text "Select at least one option."
    check "Checkout is OLTP."
    click_button "Submit and continue"

    assert_text "Question 2 of 3"
    assert_no_text "Correct choice."
    assert_no_text "Correct:"
    assert_text "Lessons completed: 0 of 27"
    refresh
    assert_text "Question 2 of 3"

    check "Use a non-null foreign key referencing orders in PostgreSQL."
    click_button "Submit and continue"
    check "Analytical scans compete with short transactions for CPU and I/O."
    check "The report can tolerate an agreed data lag."
    click_button "Show results"

    assert_text "Correct: 2 of 3"
    assert_text "Lessons completed: 1 of 27"
    assert_text "Correct choice."
    refresh
    assert_text "Correct: 2 of 3"
    assert_checked_field "Checkout is OLTP.", disabled: true

    click_button "Try again"
    assert_text "Question 1 of 3"
    assert_no_text "Correct:"
  end

  test "a networking question shows a multiline Ruby snippet" do
    visit lesson_path("22-networking")
    check "DNS resolves a name to an address."
    check "A fresh CDN response can bypass Puma."
    click_button "Submit and continue"

    assert_selector ".quiz-code", text: "socket.readpartial(4096)"
    assert_equal 5, evaluate_script("document.querySelector('.quiz-panel:not([hidden]) .quiz-code code').textContent").lines.length
  end
end
