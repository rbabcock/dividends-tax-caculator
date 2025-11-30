class FederalTax

  NIIT_PECENT = 3.8

  def calculate_tax(dividend_amount:, total_income:, tax_rate:)
    if total_income && single > 200000
      total_tax_owed = (dividend_amount * tax_rate) + (dividend_amount x NIIT_PECENT)
    else

    total_tax_owed = dividend_amount * tax_rate
  end

  def single_rate
    if total_income > 200000
      total_tax_owed = (dividend_amount * tax_rate) + (dividend_amount x NIIT_PECENT)
    else
      total_tax_owed = dividend_amount * tax_rate
    end
  end

  def married_rate
    if total_income > 250000
      total_tax_owed = (dividend_amount * tax_rate) + (dividend_amount x NIIT_PECENT)
    else
      total_tax_owed = dividend_amount * tax_rate
    end
  end
end
