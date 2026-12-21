require "test_helper"

class QuizTest < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome

  test "questions advance without feedback and the final review survives reload" do
    visit root_path
    click_link "Relational Data Modeling"
    assert_current_path lesson_path("03-sql-ranking")
    click_link "Database Fundamentals"
    assert_current_path lesson_path("00-databases-overview")

    click_button "Ответить и продолжить"
    assert_text "Выбери хотя бы один вариант."
    check "Checkout относится к OLTP."
    click_button "Ответить и продолжить"

    assert_text "Вопрос 2 из 3"
    assert_no_text "Верный вариант."
    assert_no_text "Верно:"
    assert_text "Пройдено уроков: 0 из 27"
    refresh
    assert_text "Вопрос 2 из 3"

    check "В PostgreSQL можно задать foreign key на orders."
    click_button "Ответить и продолжить"
    check "Аналитический scan может конкурировать с короткими транзакциями за CPU и I/O."
    check "Для отчёта можно явно согласовать допустимый lag."
    click_button "Показать результат"

    assert_text "Верно: 2 из 3"
    assert_text "Пройдено уроков: 1 из 27"
    assert_text "Верный вариант."
    refresh
    assert_text "Верно: 2 из 3"
    assert_checked_field "Checkout относится к OLTP.", disabled: true

    click_button "Пройти заново"
    assert_text "Вопрос 1 из 3"
    assert_no_text "Верно:"
  end

  test "a networking question shows a multiline Ruby snippet" do
    visit lesson_path("22-networking")
    check "DNS помогает найти адрес по имени."
    check "При свежем CDN cache запрос может не дойти до Puma."
    click_button "Ответить и продолжить"

    assert_selector ".quiz-code", text: "socket.readpartial(4096)"
    assert_equal 5, evaluate_script("document.querySelector('.quiz-panel:not([hidden]) .quiz-code code').textContent").lines.length
  end
end
