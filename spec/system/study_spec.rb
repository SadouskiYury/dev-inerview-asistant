require "rails_helper"

RSpec.describe "Study workspace", type: :system do
  it "plans a week and revisits a personal answer" do
    visit root_path
    click_link "My plan"
    fill_in "Goal", with: "Backend practice"
    click_button "Save plan"
    expect(page).to have_field("Goal", with: "Backend practice")
    click_link "Tell me about yourself."
    fill_in "My answer", with: "I build tools"
    click_button "Save answer"
    expect(page).to have_text("Answer saved")
    visit current_path
    expect(page).to have_field("My answer", with: "I build tools")
  end

  it "reveals a diff before the review key" do
    visit "/study/cards/r-1"
    expect(page).to have_css("details:not([open])", text: "INNER JOIN", visible: :all)
    find("summary", text: "Show patch").click if ENV["BROWSER"] == "chrome"
    expect(page).to have_text(ENV["BROWSER"] == "chrome" ? :visible : :all, "Post.joins")
    find("summary", text: "Review guide").click if ENV["BROWSER"] == "chrome"
    expect(page).to have_text(ENV["BROWSER"] == "chrome" ? :visible : :all, "INNER JOIN")
  end
end

RSpec.describe "Course and study report", type: :system do
  it "saves a ranked assignment and follows it" do
    visit "/study"
    find('input[name="order[r-1]"]').set("1")
    click_button "Save plan"
    click_link "Continue · Missing posts in the home feed →"
    fill_in "My answer", with: "Check missing authors"
    fill_in "AI prompt", with: "Keep pagination"
    fill_in "Decision and test", with: "Reject and test nil"
    check "Verdict"
    click_button "Save answer"
    expect(page).to have_text("1/5")
    click_link "← My plan"
    expect(page).to have_text("Plan complete")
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
      click_link "My plan"
      expect(page).to have_text("Quizzes · 1/27")
      expect(page).to have_text("What to review")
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

if ENV["BROWSER"] == "chrome"
  RSpec.describe "Locale switch", type: :system do
    it "fits the localized header on phones, tablets and desktops" do
      visit root_path
      initial_size = current_window.size
      %w[en ru].each do |language|
        find("#locale-picker option[value='ru']", visible: :all).select_option if language == "ru"
        expect(page).to have_css("html[lang='#{language}']")
        [320, 390, 768, 1200, 1440].each do |width|
          current_window.resize_to(width, 860)
          expect(page).to have_css(".main-links a[aria-current=page]", count: 1)
          expect(page.evaluate_script(<<~JS)).to eq(true), "#{language} at #{width}px"
            (() => {
              const header = document.querySelector(".masthead");
              const boxes = Array.from(header.querySelectorAll("a, button, select"), e => e.getBoundingClientRect());
              return header.scrollWidth <= header.clientWidth && boxes.every((box, i) =>
                box.left >= 0 && box.right <= header.clientWidth + 1 &&
                boxes.slice(i+1).every(b => b.left >= box.right || b.right <= box.left ||
                  b.top >= box.bottom || b.bottom <= box.top));
            })()
          JS
        end
      end
    ensure
      current_window.resize_to(*initial_size) if initial_size
    end

    it "keeps the active lesson and question when switching languages twice" do
      path = lesson_path("19-ruby-collections")
      visit path
      expect(page).to have_css("html[lang='en']")
      within(".quiz-panel:not([hidden])") do
        first("input[type=checkbox]").check
        click_button "Submit and continue"
      end
      expect(page).to have_text("Saved to SQLite")
      expect(page).to have_text("Question 2 of 3")

      find("#locale-picker option[value='ru']", visible: :all).select_option
      expect(page).to have_css("html[lang='ru']")
      expect(page).to have_current_path(path, ignore_query: true)
      expect(page).to have_link("Мой план")
      expect(page).to have_no_link("My plan")
      expect(page).to have_text("Вопрос 2 из 3")
      expect(page).to have_css(".quiz-question", text: /\p{Cyrillic}/)
      refresh
      expect(page).to have_css("html[lang='ru']")
      expect(page).to have_text("Вопрос 2 из 3")

      find("#locale-picker option[value='en']", visible: :all).select_option
      expect(page).to have_css("html[lang='en']")
      expect(page).to have_link("My plan")
      expect(page).to have_text("Question 2 of 3")
      expect(page).to have_no_css(".quiz-question", text: /\p{Cyrillic}/)
    end
  end
end
