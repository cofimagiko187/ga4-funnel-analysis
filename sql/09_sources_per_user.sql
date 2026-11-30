-- How many different source / medium pairs each user has.
WITH u AS (
  SELECT
    user_pseudo_id,
    COUNT(DISTINCT CONCAT(
      IFNULL(traffic_source.source, '?'), ' / ',
      IFNULL(traffic_source.medium, '?'))) AS sources
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT sources, COUNT(*) AS users
FROM u
GROUP BY sources
ORDER BY sources;
