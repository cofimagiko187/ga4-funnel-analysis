-- One source per user: the one on the user's first event in the dataset.
-- Events with the same timestamp are ordered by source and medium name.
WITH u AS (
  SELECT
    user_pseudo_id,
    ARRAY_AGG(
      STRUCT(traffic_source.source AS source, traffic_source.medium AS medium)
      ORDER BY event_timestamp, traffic_source.source, traffic_source.medium
      LIMIT 1
    )[OFFSET(0)] AS first_ts,
    LOGICAL_OR(event_name = 'purchase') AS bought
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT
  first_ts.source AS source,
  first_ts.medium AS medium,
  COUNT(*) AS users,
  COUNTIF(bought) AS buyers,
  ROUND(100 * COUNTIF(bought) / COUNT(*), 2) AS buyer_pct
FROM u
GROUP BY source, medium
ORDER BY users DESC;
