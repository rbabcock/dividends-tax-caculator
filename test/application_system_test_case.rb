require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  # Quit the browser rather than let Capybara reset it: Capybara 3.40 clears
  # storage with a "*" origin, which Chrome 159 rejects.
  def after_teardown
    page.quit
    super
  end
end
