require "capybara"

# Capybara 3.40 navigates to about:blank before clearing storage. Chrome 158
# rejects the wildcard, so use the local test server's origin, including its port.
module ChromeStorageReset
  private

  def execute_cdp(command, params = {})
    if command == "Storage.clearDataForOrigin" && params[:origin] == "*"
      params = params.merge(origin: Capybara.current_session.server.base_url)
    end
    super(command, params)
  end
end

if Capybara::VERSION == "3.40.0"
  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageReset)
end
