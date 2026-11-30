-- Audiences: each user is placed by the furthest step reached, so groups do not overlap.
WITH u AS (
  SELECT
    user_pseudo_id,
    LOGICAL_OR(event_name = 'view_item') AS viewed,
    LOGICAL_OR(event_name = 'add_to_cart') AS carted,
    LOGICAL_OR(event_name = 'begin_checkout') AS checkout,
    LOGICAL_OR(event_name = 'purchase') AS bought
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT
  CASE
    WHEN bought THEN '1 Buyers'
    WHEN checkout THEN '2 Abandoned checkout'
    WHEN carted THEN '3 Abandoned cart'
    WHEN viewed THEN '4 Viewed, no cart'
    ELSE '5 Other visitors'
  END AS audience,
  COUNT(*) AS users,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM u
GROUP BY audience
ORDER BY audience;
