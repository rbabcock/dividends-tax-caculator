# One stock and the dividends it paid during the year.
class DividendHolding
  include ActiveModel::Model
  include MoneyInput

  KINDS = { "qualified" => "Qualified", "ordinary" => "Ordinary (non-qualified)" }.freeze

  attr_reader :ticker
  attr_writer :kind
  money_attribute :amount

  validates :ticker, format: {
    with: /\A[A-Z0-9][A-Z0-9.\-]{0,9}\z/, message: "must be a stock symbol such as AAPL or BRK.B"
  }
  validates :kind, inclusion: { in: KINDS.keys }

  def ticker=(value)
    @ticker = value.to_s.strip.upcase
  end

  def kind = @kind || "qualified"
  def qualified? = kind == "qualified"
  def blank? = ticker.blank? && amount_input.blank?
end
