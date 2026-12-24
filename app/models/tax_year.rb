# Federal income tax figures for one tax year.
#
# 2026 sources:
# - Brackets, capital gains thresholds, standard deduction: IRS Rev. Proc. 2025-32,
#   sections 4.01, 4.03 and 4.14 (https://www.irs.gov/pub/irs-drop/rp-25-32.pdf)
# - Net investment income tax: IRS Topic 559 (https://www.irs.gov/taxtopics/tc559)
class TaxYear
  YEAR = 2026

  FILING_STATUSES = {
    "single" => "Single",
    "married_joint" => "Married filing jointly / surviving spouse",
    "married_separate" => "Married filing separately",
    "head_of_household" => "Head of household"
  }.freeze

  ORDINARY_RATES = %w[0.10 0.12 0.22 0.24 0.32 0.35 0.37].map(&:to_d).freeze
  QUALIFIED_RATES = %w[0 0.15 0.20].map(&:to_d).freeze
  NIIT_RATE = "0.038".to_d

  # The ceilings are the top of every bracket except the last, which has no limit.
  FIGURES = {
    "single" => {
      standard_deduction: 16_100,
      ordinary_ceilings: [ 12_400, 50_400, 105_700, 201_775, 256_225, 640_600 ],
      qualified_ceilings: [ 49_450, 545_500 ],
      niit_threshold: 200_000
    },
    "married_joint" => {
      standard_deduction: 32_200,
      ordinary_ceilings: [ 24_800, 100_800, 211_400, 403_550, 512_450, 768_700 ],
      qualified_ceilings: [ 98_900, 613_700 ],
      niit_threshold: 250_000
    },
    "married_separate" => {
      standard_deduction: 16_100,
      ordinary_ceilings: [ 12_400, 50_400, 105_700, 201_775, 256_225, 384_350 ],
      qualified_ceilings: [ 49_450, 306_850 ],
      niit_threshold: 125_000
    },
    "head_of_household" => {
      standard_deduction: 24_150,
      ordinary_ceilings: [ 17_700, 67_450, 105_700, 201_750, 256_200, 640_600 ],
      qualified_ceilings: [ 66_200, 579_600 ],
      niit_threshold: 200_000
    }
  }.freeze

  def initialize(filing_status)
    @figures = FIGURES.fetch(filing_status)
  end

  def standard_deduction = @figures[:standard_deduction]
  def niit_threshold = @figures[:niit_threshold]

  # Tax on ordinary taxable income.
  def ordinary_tax(income)
    tax_between(0, income, @figures[:ordinary_ceilings], ORDINARY_RATES)
  end

  # Tax on qualified dividends, which are stacked on top of ordinary taxable income.
  def qualified_tax(amount, on_top_of:)
    tax_between(on_top_of, on_top_of + amount, @figures[:qualified_ceilings], QUALIFIED_RATES)
  end

  private
    def tax_between(from, to, ceilings, rates)
      floors = [ 0, *ceilings ]

      rates.each_with_index.sum(0.to_d) do |rate, i|
        top = [ to, ceilings[i] ].compact.min
        bottom = [ from, floors[i] ].max
        [ top - bottom, 0 ].max * rate
      end
    end
end
