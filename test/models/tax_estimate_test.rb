require "test_helper"

class TaxEstimateTest < ActiveSupport::TestCase
  test "qualified dividends in the 15% range" do
    assert_equal 150, estimate(75_000, qualified: 1000).total_tax
  end

  test "ordinary dividends use the income tax bracket" do
    assert_equal 220, estimate(75_000, ordinary: 1000).total_tax
  end

  test "no tax when dividends fit in the standard deduction" do
    assert_equal 0, estimate(0, qualified: 5000, ordinary: 5000).total_tax
  end

  test "unused standard deduction shelters qualified dividends" do
    # 80,000 - 16,100 = 63,900 taxable; 14,450 of it is above the 0% ceiling.
    assert_equal "2167.50".to_d, estimate(0, qualified: 80_000).total_tax
  end

  test "ordinary rates apply when lower than the qualified rates" do
    # Taxable income goes from 49,450 to 50,450: 950 at 12% and 50 at 22%, not 15%.
    assert_equal 125, estimate(65_550, qualified: 1000).total_tax
  end

  test "dividends crossing into the 20% range" do
    # 1,600 at 15% and 8,400 at 20%
    assert_equal 1920, estimate(560_000, qualified: 10_000).qualified_dividend_tax
  end

  test "net investment income tax applies only above the threshold" do
    result = estimate(195_000, qualified: 10_000)
    assert_equal 190, result.net_investment_income_tax
    assert_equal 1690, result.total_tax
  end

  test "filing status changes the result" do
    assert_equal 0, estimate(75_000, status: "married_joint", qualified: 1000).total_tax
  end

  test "tax per stock adds up to the total" do
    rows = [ [ "A", "33.33", "qualified" ], [ "B", "33.33", "qualified" ], [ "C", "33.35", "qualified" ], [ "D", "10.01", "ordinary" ] ]
    result = TaxEstimate.new(filing_status: "single", other_income: "300000",
      holdings: rows.map { |ticker, amount, kind| { ticker:, amount:, kind: } })
    assert_equal result.total_tax, result.tax_by_holding.sum { |_, tax| tax }
  end

  test "accepts formatted money and ignores blank rows" do
    result = TaxEstimate.new(other_income: "$75,000.00", holdings: [ { ticker: " aapl ", amount: "1,000" }, { ticker: "", amount: "" } ])
    assert result.valid?
    assert_equal [ "AAPL" ], result.holdings.map(&:ticker)
    assert_equal 150, result.total_tax
  end

  test "zero dividends do not divide by zero" do
    assert_equal 0, estimate(75_000, qualified: 0).effective_rate
  end

  test "rejects bad input" do
    [ "", "abc", "-5", "NaN", "1e9" ].each do |amount|
      assert_not TaxEstimate.new(other_income: "1", holdings: [ { ticker: "A", amount: } ]).valid?, amount
      assert_not TaxEstimate.new(other_income: amount, holdings: [ { ticker: "A", amount: "1" } ]).valid?, amount
    end
    assert_not TaxEstimate.new(other_income: "1").valid?
    assert_not TaxEstimate.new(other_income: "1", filing_status: "x", holdings: [ { ticker: "A", amount: "1" } ]).valid?
    assert_not TaxEstimate.new(other_income: "1", holdings: [ { ticker: "A", amount: "1", kind: "x" } ]).valid?
  end

  private
    def estimate(other_income, status: "single", **dividends)
      TaxEstimate.new(filing_status: status, other_income:,
        holdings: dividends.map { |kind, amount| { ticker: "TEST", amount:, kind: kind.to_s } }).tap { |e| assert e.valid?, e.errors.full_messages.to_s }
    end
end
