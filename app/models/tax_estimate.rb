# Estimates the extra federal tax caused by a year's dividends: the tax owed with
# the dividends, minus the tax owed on the same income without them.
class TaxEstimate
  include ActiveModel::Model
  include MoneyInput

  attr_writer :filing_status
  attr_reader :holdings
  money_attribute :other_income

  validates :filing_status, inclusion: { in: TaxYear::FILING_STATUSES.keys }
  validate :holdings_are_valid

  def initialize(attributes = {})
    @holdings = []
    super
  end

  def filing_status = @filing_status || "single"

  # Rows left completely empty are ignored.
  def holdings=(rows)
    @holdings = Array(rows).map { |row| DividendHolding.new(row) }.reject(&:blank?)
  end

  def total_dividends = holdings.sum(0.to_d, &:amount)
  def qualified_dividends = holdings.select(&:qualified?).sum(0.to_d, &:amount)
  def ordinary_dividends = total_dividends - qualified_dividends

  def ordinary_dividend_tax
    (year.ordinary_tax(ordinary_taxable_income) - tax_without_dividends).round(2)
  end

  # The IRS worksheet charges whichever is lower: the special qualified dividend
  # rates, or ordinary rates on everything. The second can win by a few dollars
  # because the 0% rate ends slightly before the 12% bracket does.
  def qualified_dividend_tax
    [
      year.qualified_tax(taxable_qualified_dividends, on_top_of: ordinary_taxable_income),
      year.ordinary_tax(taxable_income) - year.ordinary_tax(ordinary_taxable_income)
    ].min.round(2)
  end

  def net_investment_income_tax
    over_threshold = [ other_income + total_dividends - year.niit_threshold, 0 ].max
    ([ total_dividends, over_threshold ].min * TaxYear::NIIT_RATE).round(2)
  end

  def total_tax
    ordinary_dividend_tax + qualified_dividend_tax + net_investment_income_tax
  end

  def after_tax_dividends = total_dividends - total_tax

  def effective_rate
    total_dividends.zero? ? 0.to_d : total_tax / total_dividends * 100
  end

  # Each holding paired with its proportional share of the tax.
  def tax_by_holding
    shares = Hash.new(0.to_d).compare_by_identity
    add_shares(shares, holdings.select(&:qualified?), qualified_dividend_tax)
    add_shares(shares, holdings.reject(&:qualified?), ordinary_dividend_tax)
    add_shares(shares, holdings, net_investment_income_tax)
    holdings.map { |holding| [ holding, shares[holding] ] }
  end

  private
    def year = TaxYear.new(filing_status)

    def taxable_income
      [ other_income + total_dividends - year.standard_deduction, 0 ].max
    end

    # The deduction is used against ordinary income first.
    def ordinary_taxable_income
      [ other_income + ordinary_dividends - year.standard_deduction, 0 ].max
    end

    def taxable_qualified_dividends = taxable_income - ordinary_taxable_income

    def tax_without_dividends
      year.ordinary_tax([ other_income - year.standard_deduction, 0 ].max)
    end

    # Rounds the running total rather than each share, so shares add up to the tax.
    def add_shares(shares, group, tax)
      total = group.sum(0.to_d, &:amount)
      return if total.zero?

      running = allocated = 0.to_d
      group.each do |holding|
        running += holding.amount
        share = (tax * running / total).round(2) - allocated
        allocated += share
        shares[holding] += share
      end
    end

    def holdings_are_valid
      errors.add(:base, "Add at least one stock and its dividends") if holdings.empty?

      holdings.each_with_index do |holding, i|
        next if holding.valid?

        holding.errors.full_messages.each { |message| errors.add(:base, "Stock #{i + 1}: #{message}") }
      end
    end
end
