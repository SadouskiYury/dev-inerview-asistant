require "rails_helper"

RSpec.describe "Study workspace", type: :system do
  it "plans a week and revisits a personal answer" do
    visit root_path
    click_link "Мой план"
    fill_in "Цель", with: "Backend practice"
    click_button "Сохранить план"
    expect(page).to have_field("Цель", with: "Backend practice")
    click_link "Tell me about yourself."
    fill_in "Мой ответ", with: "I build tools"
    click_button "Сохранить ответ"
    expect(page).to have_text("Ответ сохранён")
    visit current_path
    expect(page).to have_field("Мой ответ", with: "I build tools")
  end

  it "reveals a diff before the review key" do
    visit "/study/cards/r-1"
    expect(page).to have_css("details:not([open])", text: "INNER JOIN", visible: :all)
    find("summary", text: "Показать патч").click if ENV["BROWSER"] == "chrome"
    expect(page).to have_text(:all, "Post.joins")
    find("summary", text: "Разбор").click if ENV["BROWSER"] == "chrome"
    expect(page).to have_text(:all, "INNER JOIN")
  end
end

RSpec.describe "Course and study report", type: :system do
  it "saves a ranked assignment and follows it" do
    visit "/study"
    find('input[name="order[r-1]"]').set("1")
    click_button "Сохранить план"
    click_link "Продолжить · Лента без автора →"
    fill_in "Мой ответ", with: "Check missing authors"
    fill_in "Промпт для AI", with: "Keep pagination"
    fill_in "Вердикт и тест", with: "Reject and test nil"
    check "Вердикт"
    click_button "Сохранить ответ"
    expect(page).to have_text("1/5")
    click_link "← Мой план"
    expect(page).to have_text("План выполнен")
    expect(page).to have_text("Вердикт 1/1")
  end

  if ENV["BROWSER"] == "chrome"
    it "persists a completed JavaScript quiz and opens the report" do
      visit root_path
      3.times do |i|
        within(".quiz-panel:not([hidden])") do
          first("input[type=checkbox]").check
          click_button(i == 2 ? "Показать результат" : "Ответить и продолжить")
        end
        expect(page).to have_text("Сохранено в SQLite")
      end
      click_link "Мой план"
      expect(page).to have_text("Тесты · 1/27")
      expect(page).to have_text("Что повторить")
    end
  end
end
