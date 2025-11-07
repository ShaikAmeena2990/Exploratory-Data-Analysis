SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'data';

SELECT * FROM data
LIMIT 10;

SELECT COUNT(*) AS total_rows FROM data;


SELECT
  MIN(n_flows) AS min_n_flows,
  MAX(n_flows) AS max_n_flows,
  AVG(n_flows) AS avg_n_flows,
  STDDEV(n_flows) AS stddev_n_flows,
  
  MIN(n_packets) AS min_n_packets,
  MAX(n_packets) AS max_n_packets,
  AVG(n_packets) AS avg_n_packets,
  STDDEV(n_packets) AS stddev_n_packets,
  
  MIN(n_bytes) AS min_n_bytes,
  MAX(n_bytes) AS max_n_bytes,
  AVG(n_bytes) AS avg_n_bytes,
  STDDEV(n_bytes) AS stddev_n_bytes
  
FROM data;


SELECT ROUND(tcp_udp_ratio_packets::numeric, 2) AS tcp_udp_ratio_packets_rounded, COUNT(*) AS cnt
FROM data
GROUP BY tcp_udp_ratio_packets_rounded
ORDER BY cnt DESC
LIMIT 10;


SELECT DISTINCT DATE(time) as date_only
FROM data
ORDER BY date_only ASC;


SELECT 
  DATE(time) as date_only,
  SUM(n_flows) AS daily_sum_flows,
  AVG(n_flows) AS daily_avg_flows,
  SUM(n_bytes) AS daily_sum_bytes,
  AVG(n_bytes) AS daily_avg_bytes
FROM data
GROUP BY date_only
ORDER BY date_only ASC;


SELECT
  CORR(n_flows, n_packets) AS corr_nflows_npackets,
  CORR(n_flows, n_bytes) AS corr_nflows_nbytes,
  CORR(n_packets, n_bytes) AS corr_npackets_nbytes
FROM data;



WITH stats AS (
  SELECT
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY n_flows) AS q1,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY n_flows) AS q3
  FROM data
)
SELECT *
FROM data, stats
WHERE n_flows < (q1 - 1.5 * (q3 - q1))
   OR n_flows > (q3 + 1.5 * (q3 - q1));


SELECT
  DATE(time) AS date_only,
  AVG(n_bytes) AS avg_bytes
FROM data
GROUP BY date_only
ORDER BY date_only;