-- SQL Question 1: Filtering and Ordering
SELECT
    campaign_id,
    campaign_name
FROM Campaigns
WHERE start_date BETWEEN DATE '2026-04-01' AND DATE '2026-04-30'
  AND budget > 5000.00
ORDER BY budget DESC;


-- SQL Question 2: CPC by campaign_id + device_type
WITH campaign_list AS (
    SELECT 'CID-ABC111' AS campaign_id
    UNION ALL SELECT 'CID-ABC222'
    UNION ALL SELECT 'CID-ABC333'
),
all_combinations AS (
    SELECT DISTINCT
        cl.campaign_id,
        am.device_type
    FROM campaign_list cl
    JOIN AdMetrics am
      ON am.campaign_id = cl.campaign_id
),
period_metrics AS (
    SELECT
        campaign_id,
        device_type,
        SUM(COALESCE(spend, 0)) AS total_spend,
        SUM(COALESCE(clicks, 0)) AS total_clicks
    FROM AdMetrics
    WHERE report_date BETWEEN DATE '2026-04-01' AND DATE '2026-04-30'
      AND campaign_id IN ('CID-ABC111', 'CID-ABC222', 'CID-ABC333')
    GROUP BY campaign_id, device_type
)
SELECT
    ac.campaign_id,
    ac.device_type,
    CASE
        WHEN COALESCE(pm.total_clicks, 0) = 0 THEN 0
        ELSE COALESCE(pm.total_spend, 0) / pm.total_clicks
    END AS cpc
FROM all_combinations ac
LEFT JOIN period_metrics pm
  ON pm.campaign_id = ac.campaign_id
 AND pm.device_type = ac.device_type
ORDER BY ac.campaign_id, ac.device_type;


-- SQL Question 3: Advertiser + Campaign performance report
WITH advertiser_list AS (
    SELECT 'ADV-111' AS advertiser_id
    UNION ALL SELECT 'ADV-222'
    UNION ALL SELECT 'ADV-333'
),
campaign_metrics AS (
    SELECT
        campaign_id,
        SUM(COALESCE(impressions, 0)) AS total_impressions,
        SUM(COALESCE(clicks, 0)) AS total_clicks,
        SUM(COALESCE(spend, 0)) AS total_spend
    FROM AdMetrics
    GROUP BY campaign_id
)
SELECT
    al.advertiser_id,
    c.campaign_id,
    c.campaign_name,
    COALESCE(cm.total_impressions, 0) AS total_impressions,
    COALESCE(cm.total_clicks, 0) AS total_clicks,
    COALESCE(cm.total_spend, 0) AS total_spend
FROM advertiser_list al
LEFT JOIN Campaigns c
  ON c.advertiser_id = al.advertiser_id
LEFT JOIN campaign_metrics cm
  ON cm.campaign_id = c.campaign_id
ORDER BY total_impressions DESC, total_spend DESC;