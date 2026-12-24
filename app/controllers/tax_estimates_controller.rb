class TaxEstimatesController < ApplicationController
  def new
    @estimate = TaxEstimate.new
  end

  # Nothing is saved: the estimate is calculated and shown on the same page.
  def create
    @estimate = TaxEstimate.new(estimate_params)
    @calculated = @estimate.valid?
    render :new, status: @calculated ? :ok : :unprocessable_entity
  end

  private
    def estimate_params
      params.expect(tax_estimate: [ :filing_status, :other_income, holdings: [ [ :ticker, :amount, :kind ] ] ])
    end
end
