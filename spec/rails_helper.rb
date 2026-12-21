ENV["RAILS_ENV"] = "test"
require_relative "../config/environment"
require "rspec/rails"
require "capybara/rspec"

RSpec.configure do |config|
  config.before { StudyStore.reset_test! }
  config.before(:each, type: :system) { ENV["BROWSER"] == "chrome" ? driven_by(:selenium, using: :headless_chrome) : driven_by(:rack_test) }
end
