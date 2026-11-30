-- One device per user (first event), and whether the user ever purchased.
WITH u AS (
  SELECT
    user_pseudo_id,
    ARRAY_AGG(device.category
      ORDER BY event_timestamp, device.category LIMIT 1)[OFFSET(0)] AS device,
    LOGICAL_OR(event_name = 'purchase') AS bought
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT
  device,
  COUNT(*) AS users,
  COUNTIF(bought) AS buyers,
  ROUND(100 * COUNTIF(bought) / COUNT(*), 2) AS buyer_pct
FROM u
GROUP BY device
ORDER BY users DESC;
