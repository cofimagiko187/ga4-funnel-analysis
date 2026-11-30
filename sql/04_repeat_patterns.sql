-- Repeated IDs grouped by pattern. The 60-second threshold is an analysis choice.
WITH d AS (
  SELECT
    ecommerce.transaction_id AS id,
    COUNT(*) AS times,
    COUNT(DISTINCT user_pseudo_id) AS users,
    COUNT(DISTINCT ecommerce.purchase_revenue_in_usd) AS amounts,
    (MAX(event_timestamp) - MIN(event_timestamp)) / 1000000 AS seconds_apart
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name = 'purchase'
    AND ecommerce.transaction_id IS NOT NULL
  AND ecommerce.transaction_id != '(not set)'
  GROUP BY id
  HAVING COUNT(*) > 1
)
SELECT
  users = 1 AS same_user,
  amounts <= 1 AS same_amount,
  seconds_apart <= 60 AS within_minute,
  COUNT(*) AS order_ids,
  SUM(times - 1) AS extra_events
FROM d
GROUP BY same_user, same_amount, within_minute
ORDER BY order_ids DESC;
