# Chrome 158 rejects the "*" origin that Capybara 3.40.0 passes to
# Storage.clearDataForOrigin when it resets the session ("invalid argument:
# * is not a valid URL"), so every feature spec fails in its teardown.
# Fall back to clearing all cookies, as Capybara does since
# teamcapybara/capybara@0a1a87b (not released yet). The app does not use
# localStorage. Remove this file once a Capybara release includes the fix.
require "capybara/selenium/driver"

if Gem::Version.new(Capybara::VERSION) <= Gem::Version.new("3.40.0")
  module ChromeResetWithoutWildcardOrigin
    def execute_cdp(cmd, params = {})
      super
    rescue Selenium::WebDriver::Error::InvalidArgumentError
      raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

      super("Network.clearBrowserCookies")
    end
  end

  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcardOrigin)
end
