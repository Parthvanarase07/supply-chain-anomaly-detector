-- 1. Overview: Total Shipments, Average Delay, and High/Critical Count
SELECT
    COUNT(*) AS total_shipments,
    ROUND(AVG(estimated_delay_days), 2) AS avg_delay_days,
    COUNT(*) FILTER (WHERE risk_level IN ('High', 'Critical')) AS high_critical_alerts,
    COUNT(DISTINCT location) AS active_ports_and_hubs
FROM risk_events
WHERE raw_message <> '{{ $json.body.text }}';

-- 2. Event Count & Average Delay by Risk Level
SELECT
    risk_level,
    COUNT(*) AS incident_count,
    ROUND(AVG(estimated_delay_days), 2) AS avg_delay_days,
    SUM(estimated_delay_days) AS total_delay_days
FROM risk_events
WHERE raw_message <> '{{ $json.body.text }}'
GROUP BY risk_level
ORDER BY total_delay_days DESC;

-- 3. Top Disruption Causes Ranked by Total Delay Days
SELECT
    issue_type,
    COUNT(*) AS incident_count,
    SUM(estimated_delay_days) AS total_delay_days,
    ROUND(AVG(estimated_delay_days), 2) AS avg_delay_days
FROM risk_events
WHERE raw_message <> '{{ $json.body.text }}'
GROUP BY issue_type
ORDER BY total_delay_days DESC;

-- 4. Highest-Risk Ports/Locations (High & Critical Incidents)
SELECT
    location,
    COUNT(*) AS high_critical_count,
    SUM(estimated_delay_days) AS total_delay_days
FROM risk_events
WHERE raw_message <> '{{ $json.body.text }}'
  AND risk_level IN ('High', 'Critical')
GROUP BY location
ORDER BY high_critical_count DESC, total_delay_days DESC;

-- 5. Clean Disruption Log (Deduplicated & Standardized Tracking IDs)
SELECT DISTINCT ON (REPLACE(tracking_id, '#', ''))
    REPLACE(tracking_id, '#', '') AS tracking_id,
    location,
    issue_type,
    risk_level,
    estimated_delay_days,
    summary,
    created_at
FROM risk_events
WHERE raw_message <> '{{ $json.body.text }}'
ORDER BY REPLACE(tracking_id, '#', ''), created_at DESC;
