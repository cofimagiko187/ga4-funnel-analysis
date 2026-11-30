-- How many purchase events have no transaction ID, and how many IDs are unique.
-- Extra repeats = purchase_events - missing_id - unique_orders
SELECT
  COUNT(*) AS purchase_events,
  COUNTIF(ecommerce.transaction_id IS NULL
          OR ecommerce.transaction_id = '(not set)') AS missing_id,
  COUNT(DISTINCT NULLIF(ecommerce.transaction_id, '(not set)')) AS unique_orders
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE event_name = 'purchase';
