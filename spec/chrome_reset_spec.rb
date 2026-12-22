require "rails_helper"

RSpec.describe Capybara::Selenium::Driver::ChromeDriver do
  it "clears cookies and local storage for the Rails server after navigating away" do
    origin = "http://127.0.0.1:41239"
    allow(Capybara).to receive(:current_session).and_return(double(server: double(base_url: origin)))
    browser = double(navigate: double(to: nil))
    driver = Capybara::Selenium::Driver.new(nil, browser: :chrome)
    driver.instance_variable_set(:@browser, browser)
    driver.singleton_class.include(described_class)
    allow(driver).to receive_messages(window_handles: ["main"], switch_to_window: nil,
                                      chromedriver_version: 158, wait_for_empty_page: nil)

    expect(browser).to receive(:execute_cdp).with("Storage.clearDataForOrigin",
                                                 origin: origin, storageTypes: "cookies,local_storage")
    driver.reset!
  end
end
