# frozen_string_literal: true

require 'capybara/selenium/driver'

# Chrome 158 rejects `Storage.clearDataForOrigin` with `origin: '*'`, which Capybara sends in `ChromeDriver#reset!`.
# Clear all cookies instead, and the other storage types only for the app server's origin.
# Remove this file when a Capybara release fixes it: https://github.com/teamcapybara/capybara/issues/2865
module ClearStorageWithoutWildcardOrigin
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    types = params[:storageTypes].to_s.split(',')
    super('Network.clearBrowserCookies') if types.delete('cookies')

    origin = Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin: origin, storageTypes: types.join(','))) if origin && types.any?
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageWithoutWildcardOrigin)
