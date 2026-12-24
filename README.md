# Dividend Tax Calculator

A Rails app that estimates the US federal tax on a year of stock dividends. Enter your filing status, your other
income, and each stock with the dividends it paid. Nothing you enter is saved.

## Running it

Needs the Ruby version in `.ruby-version`.

    bin/setup

Then open http://localhost:3000.

## Tests

    bin/rails test
    bin/rails test:system   # needs Chrome

## Tax figures

The rates are for tax year 2026 and live in `app/models/tax_year.rb`, with links to the IRS sources. They change
every year, so update that file for a new tax year. The calculation itself is in `app/models/tax_estimate.rb`.

The estimate assumes the standard deduction and treats other income as ordinary income. It leaves out state tax,
credits, capital gains, the REIT dividend deduction, foreign tax and the alternative minimum tax.
