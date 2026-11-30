-- Rule: same user and same transaction ID = one order (keep the first event).
-- Events without a transaction ID cannot be checked and are not counted here.
SELECT COUNT(*) AS clean_orders
FROM (
  SELECT 1
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name = 'purchase'
    AND ecommerce.transaction_id IS NOT NULL
  AND ecommerce.transaction_id != '(not set)'
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY user_pseudo_id, ecommerce.transaction_id
    ORDER BY event_timestamp
  ) = 1
);
