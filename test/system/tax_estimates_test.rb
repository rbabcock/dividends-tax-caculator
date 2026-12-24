require "application_system_test_case"

class TaxEstimatesTest < ApplicationSystemTestCase
  test "adding and removing stocks, then calculating" do
    visit root_url
    fill_in "Other income for the year ($)", with: "75,000"
    fill_in "Stock", with: "AAPL"
    fill_in "Yearly dividends ($)", with: "1000"

    2.times { click_on "+ Add another stock" }
    assert_selector ".holding", count: 3
    within all(".holding")[1] do
      fill_in "Stock", with: "O"
      fill_in "Yearly dividends ($)", with: "1000"
      select "Ordinary (non-qualified)", from: "Type"
    end
    within(all(".holding")[2]) { click_on "Remove" }
    assert_selector ".holding", count: 2

    click_on "Calculate tax"
    assert_selector ".total", text: "$370.00"
    assert_selector ".results td", text: "AAPL"
  end
end
