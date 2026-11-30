-- Session funnel by device. A step counts if it happened anywhere in the session.
WITH s AS (
  SELECT
    CONCAT(user_pseudo_id, '-', CAST((SELECT value.int_value
      FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)) AS session_id,
    ANY_VALUE(device.category) AS device,
    LOGICAL_OR(event_name = 'view_item') AS viewed,
    LOGICAL_OR(event_name = 'add_to_cart') AS carted,
    LOGICAL_OR(event_name = 'begin_checkout') AS checkout,
    LOGICAL_OR(event_name = 'purchase') AS bought
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY session_id
)
SELECT
  device,
  COUNT(*) AS sessions,
  COUNTIF(viewed) AS viewed,
  COUNTIF(viewed AND carted) AS carted,
  COUNTIF(viewed AND carted AND checkout) AS checkout,
  COUNTIF(viewed AND carted AND checkout AND bought) AS bought
FROM s
WHERE session_id IS NOT NULL
GROUP BY device;
