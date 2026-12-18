-- Business metric: Net Merchandise Revenue
--
-- Definition:
-- Positive merchandise sales minus merchandise credit notes.
-- Excludes shipping, fees, discounts and other adjustments.
-- Transactions with missing customer IDs are retained.

SELECT
    ROUND(SUM(line_amount), 2) AS net_merchandise_revenue

FROM main.fct_retail_transactions

WHERE line_category = 'merchandise_candidate'
  AND transaction_type IN (
      'positive_sale',
      'credit_note'
  );