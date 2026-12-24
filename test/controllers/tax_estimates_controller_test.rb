require "test_helper"

class TaxEstimatesControllerTest < ActionDispatch::IntegrationTest
  test "shows the form" do
    [ root_path, tax_estimate_path ].each do |path|
      get path
      assert_response :success
      assert_select "[data-holdings-target=list] .holding", 1
      assert_select ".results", 0
    end
  end

  test "calculates tax for several stocks" do
    post tax_estimate_path, params: { tax_estimate: { filing_status: "single", other_income: "75,000", holdings: [
      { ticker: "AAPL", amount: "1000", kind: "qualified" }, { ticker: "O", amount: "1000", kind: "ordinary" }
    ] } }
    assert_response :success
    assert_select ".total", "$370.00"
    assert_select ".results tbody td", "AAPL"
  end

  test "shows errors, keeps what was typed and escapes it" do
    post tax_estimate_path, params: { tax_estimate: { filing_status: "single", other_income: "lots", holdings: [
      { ticker: "<b>", amount: "abc", kind: "qualified" }
    ] } }
    assert_response :unprocessable_entity
    assert_select ".errors li", 3
    assert_select "input[value=lots]"
    assert_select "input[value=abc]"
    assert_select ".results", 0
  end

  test "handles missing stocks and malformed requests" do
    post tax_estimate_path, params: { tax_estimate: { other_income: "1" } }
    assert_response :unprocessable_entity
    post tax_estimate_path
    assert_response :bad_request
  end
end
