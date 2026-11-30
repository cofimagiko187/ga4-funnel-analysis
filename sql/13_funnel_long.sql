-- Ordered session funnel (as in 07), one row per step and device, for the dashboard.
WITH e AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params)
     WHERE key = 'ga_session_id') AS sid,
    device.category AS device,
    event_name,
    event_timestamp AS ts
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name IN ('view_item', 'add_to_cart', 'begin_checkout', 'purchase')
),
a AS (
  SELECT *, MIN(IF(event_name = 'view_item', ts, NULL))
    OVER (PARTITION BY user_pseudo_id, sid) AS t_view
  FROM e
),
b AS (
  SELECT *, MIN(IF(event_name = 'add_to_cart' AND ts >= t_view, ts, NULL))
    OVER (PARTITION BY user_pseudo_id, sid) AS t_cart
  FROM a
),
c AS (
  SELECT *, MIN(IF(event_name = 'begin_checkout' AND ts >= t_cart, ts, NULL))
    OVER (PARTITION BY user_pseudo_id, sid) AS t_check
  FROM b
),
s AS (
  SELECT
    user_pseudo_id,
    sid,
    ANY_VALUE(device) AS device,
    LOGICAL_OR(t_view IS NOT NULL) AS viewed,
    LOGICAL_OR(t_cart IS NOT NULL) AS carted,
    LOGICAL_OR(t_check IS NOT NULL) AS checkout,
    LOGICAL_OR(event_name = 'purchase' AND ts >= t_check) AS bought
  FROM c
  WHERE sid IS NOT NULL
  GROUP BY user_pseudo_id, sid
),
t AS (
  SELECT
    device,
    COUNTIF(viewed) AS viewed,
    COUNTIF(carted) AS carted,
    COUNTIF(checkout) AS checkout,
    COUNTIF(bought) AS bought
  FROM s
  GROUP BY device
)
SELECT step, device, sessions
FROM t
UNPIVOT (sessions FOR step IN (
  viewed AS '1 View product',
  carted AS '2 Add to cart',
  checkout AS '3 Begin checkout',
  bought AS '4 Purchase'
))
ORDER BY step, device;
