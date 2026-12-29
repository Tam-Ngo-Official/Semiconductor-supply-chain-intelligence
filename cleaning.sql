-- Semiconductor Supply Chain Intelligence: cleaning logic (SQL equivalents)
-- No rows deleted, no source values changed. Added fields only.

-- fab_capacity: node band + zero-capacity flag
SELECT *,
  CASE WHEN process_node_nm <= 7  THEN 'Leading (<=7nm)'
       WHEN process_node_nm <= 28 THEN 'Mature (8-28nm)'
       ELSE 'Legacy (>28nm)' END AS node_band,
  (monthly_wafer_capacity = 0) AS capacity_is_zero
FROM fab_capacity;

-- fab_capacity: capacity share of year %
SELECT year, country_iso3,
  SUM(monthly_wafer_capacity) * 100.0
    / SUM(SUM(monthly_wafer_capacity)) OVER (PARTITION BY year)
    AS capacity_share_of_year_pct
FROM fab_capacity
GROUP BY year, country_iso3;

-- export_controls: administration label
SELECT *,
  CASE WHEN is_trump_1_0 = 1 THEN 'Trump 1.0'
       WHEN is_biden = 1 THEN 'Biden'
       WHEN is_trump_2_0 = 1 THEN 'Trump 2.0'
       ELSE 'Other' END AS administration
FROM export_controls;

-- ai_chip_market: efficiency + revenue check + share of year
SELECT *,
  fp16_tflops / NULLIF(tdp_watts, 0) AS tflops_per_watt,
  estimated_shipments_units * estimated_asp_usd / 1000000.0 AS revenue_check_usd_m,
  estimated_revenue_usd_m * 100.0
    / SUM(estimated_revenue_usd_m) OVER (PARTITION BY year)
    AS revenue_share_of_year_pct
FROM ai_chip_market;

-- chip_prices: index to first observation = 100 per product
SELECT *,
  price * 100.0 / FIRST_VALUE(price) OVER (
    PARTITION BY product ORDER BY year_month
  ) AS price_index_first_100
FROM chip_prices;

-- company financials: intensities + segment share
SELECT *,
  rd_spend_usd_bn * 100.0 / NULLIF(revenue_usd_bn, 0) AS rd_intensity_pct,
  capex_usd_bn * 100.0 / NULLIF(revenue_usd_bn, 0) AS capex_intensity_pct,
  revenue_usd_bn * 100.0
    / SUM(revenue_usd_bn) OVER (PARTITION BY year, segment_group)
    AS revenue_share_of_segment_group_pct
FROM chip_companies_financials;
