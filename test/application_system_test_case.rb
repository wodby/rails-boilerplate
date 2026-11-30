require "test_helper"

# Capybara 3.40.0 resets Chrome between tests by clearing storage for the "*"
# origin, which Chrome 158 and later reject with "* is not a valid URL". Clear
# cookies browser-wide and the remaining storage for the test server's origin
# instead. Drop this once a Capybara release handles it
# (https://github.com/teamcapybara/capybara/issues/2865).
if Gem.loaded_specs["capybara"].version <= Gem::Version.new("3.40.0")
  module ChromeResetWithoutWildcardOrigin
    private

    def execute_cdp(cmd, params = {})
      return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

      types = params[:storageTypes].to_s.split(",")
      super("Network.clearBrowserCookies") if types.delete("cookies")

      origin = Capybara.current_session.server&.base_url
      super(cmd, params.merge(origin: origin, storageTypes: types.join(","))) if origin && types.any?
    end
  end

  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcardOrigin)
end

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
