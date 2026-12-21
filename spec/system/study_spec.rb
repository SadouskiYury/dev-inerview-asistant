require "rails_helper"

RSpec.describe "Study workspace", type: :system do
  it "plans a week and revisits a personal answer" do
    visit root_path
    click_link "Мой план"
    fill_in "Цель", with: "Backend practice"
    click_button "Сохранить план"
    expect(page).to have_field("Цель", with: "Backend practice")
    click_link "Tell me about yourself."
    fill_in "My answer", with: "I build tools"
    click_button "Save answer"
    expect(page).to have_text("Ответ сохранён")
    visit current_path
    expect(page).to have_field("My answer", with: "I build tools")
  end

  it "reveals a diff before the review key" do
    visit "/study/cards/r-1"
    expect(page).to have_css("details:not([open])", text: "INNER JOIN", visible: :all)
    find("summary", text: "Show patch").click if ENV["BROWSER"] == "chrome"
    expect(page).to have_text(:all, "Post.joins")
    find("summary", text: "Review guide").click if ENV["BROWSER"] == "chrome"
    expect(page).to have_text(:all, "INNER JOIN")
  end
end

RSpec.describe "Course and study report", type: :system do
  it "saves a ranked assignment and follows it" do
    visit "/study"
    find('input[name="order[r-1]"]').set("1")
    click_button "Сохранить план"
    click_link "Продолжить · Missing posts in the home feed →"
    fill_in "My answer", with: "Check missing authors"
    fill_in "AI prompt", with: "Keep pagination"
    fill_in "Decision and test", with: "Reject and test nil"
    check "Verdict"
    click_button "Save answer"
    expect(page).to have_text("1/5")
    click_link "← Мой план"
    expect(page).to have_text("План выполнен")
    expect(page).to have_text("Verdict 1/1")
  end

  if ENV["BROWSER"] == "chrome"
    it "persists a completed JavaScript quiz and opens the report" do
      visit root_path
      3.times do |i|
        within(".quiz-panel:not([hidden])") do
          first("input[type=checkbox]").check
          click_button(i == 2 ? "Show results" : "Submit and continue")
        end
        expect(page).to have_text("Saved to SQLite")
      end
      click_link "Мой план"
      expect(page).to have_text("Тесты · 1/27")
      expect(page).to have_text("Что повторить")
    end
  end
end

RSpec.describe "Primary navigation", type: :system do
  it "opens Behavioral from the course and returns through login" do
    visit root_path
    click_link "Behavioral"
    expect(page).to have_css(".question-row", count: 23)
    click_link "Tell me about yourself."
    expect(page).to have_field("My answer")
    click_button "Sign out"
    click_link "Behavioral"
    fill_in "Username", with: "tester"
    fill_in "Password", with: "example password"
    click_button "Sign in"
    expect(page).to have_current_path("/behavioral")
  end
end
