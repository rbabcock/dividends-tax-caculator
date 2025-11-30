class FederalTax

  NIIT_PERCENT = 3.8

  def calculate_tax(dividend_amount:, total_income:, tax_rate:, filing_status:)
    niit_threshold = filing_status == 'single' ? 200000 : 250000

    base_tax = dividend_amount * tax_rate

    if total_income > niit_threshold
      niit_tax = dividend_amount * (NIIT_PERCENT / 100.0)
      total_tax_owed = base_tax + niit_tax
    else
      total_tax_owed = base_tax
    end

    total_tax_owed
  end
end
