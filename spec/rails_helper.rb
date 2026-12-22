ENV["RAILS_ENV"] = "test"
require_relative "../config/environment"
abort "Tests require RAILS_ENV=test" unless Rails.env.test?
require "rspec/rails"
require "capybara/rspec"
require_relative "../test/support/chrome_storage_reset"

RSpec.configure do |config|
  config.before { StudyStore.reset_test! }
  config.before(:each, type: :system) { ENV["BROWSER"] == "chrome" ? driven_by(:selenium, using: :headless_chrome) : driven_by(:rack_test) }
  config.before(:each, type: :request) do |example|
    post "/setup", params: { login: "tester", password: "example password" } unless example.metadata[:anonymous]
  end
  config.before(:each, type: :system) do
    visit "/login"
    fill_in "Username", with: "tester"
    fill_in "Password", with: "example password"
    click_button "Create admin"
    expect(page).to have_text("Workspace access")
  end
end
