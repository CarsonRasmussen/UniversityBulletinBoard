require "test_helper"
require "selenium-webdriver"

Selenium::WebDriver.logger.level = :warn

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1280, 900 ]

  # Start each test with a fresh browser. Chrome 158 rejects Capybara 3.40's
  # wildcard-origin storage reset; quitting also isolates cookies and storage.
  def after_teardown
    Capybara.current_session.driver.quit
    super
  end
end
