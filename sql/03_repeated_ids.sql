-- One row per transaction ID that appears more than once.
-- event_timestamp is in microseconds, hence the division.
SELECT
  ecommerce.transaction_id,
  COUNT(*) AS times,
  COUNT(DISTINCT user_pseudo_id) AS users,
  COUNT(DISTINCT ecommerce.purchase_revenue_in_usd) AS amounts,
  (MAX(event_timestamp) - MIN(event_timestamp)) / 1000000 AS seconds_apart
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE event_name = 'purchase'
  AND ecommerce.transaction_id IS NOT NULL
  AND ecommerce.transaction_id != '(not set)'
GROUP BY ecommerce.transaction_id
HAVING COUNT(*) > 1
ORDER BY times DESC;
