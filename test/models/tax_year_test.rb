require "test_helper"

class TaxYearTest < ActiveSupport::TestCase
  # The tax at the start of the 37% bracket, as printed in Rev. Proc. 2025-32.
  test "brackets match the cumulative tax published by the IRS" do
    {
      "single" => [ 640_600, "192979.25" ],
      "married_joint" => [ 768_700, "206583.50" ],
      "married_separate" => [ 384_350, "103291.75" ],
      "head_of_household" => [ 640_600, "191171" ]
    }.each do |status, (income, tax)|
      assert_equal tax.to_d, TaxYear.new(status).ordinary_tax(income), status
      assert_equal tax.to_d + 370, TaxYear.new(status).ordinary_tax(income + 1000), status
    end
  end
end
