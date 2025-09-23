-- ===============================================================
-- Forecast Tables (AI.FORECAST)
-- ===============================================================
-- Purpose:
--   Use BigQuery AI.FORECAST to generate 30-day forward forecasts
--   of CO₂ emissions at different aggregation levels.
--
-- Forecast Tables:
--   1. forecast_total      → overall emissions forecast
--   2. forecast_by_project → emissions forecast per project
--   3. forecast_by_region  → emissions forecast per region
--   4. forecast_by_service → emissions forecast per service
--
-- Columns Returned by AI.FORECAST:
--   - date: predicted timestamp
--   - forecast_value: predicted emissions_kgco2
--   - confidence_interval_lower / upper: range of 90% confidence
--
-- Notes:
--   - Input views are defined in create_analytics_views.sql.
--   - horizon = 30 days
--   - confidence_level = 0.9 (90%)
-- ===============================================================

-- 1. Forecast total emissions (all projects, services, regions)
CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.forecast_total` AS
SELECT *
FROM AI.FORECAST(
  (SELECT date, SUM(emissions_kgco2) AS emissions_kgco2
   FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
   GROUP BY date
   ORDER BY date),
  timestamp_col    => 'date',
  data_col         => 'emissions_kgco2',
  horizon          => 30,
  confidence_level => 0.9
);

-- 2. Forecast by project
CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.forecast_by_project` AS
SELECT *
FROM AI.FORECAST(
  (SELECT date, project_id, SUM(emissions_kgco2) AS emissions_kgco2
   FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
   GROUP BY date, project_id
   ORDER BY date, project_id),
  timestamp_col    => 'date',
  data_col         => 'emissions_kgco2',
  id_cols          => ['project_id'],
  horizon          => 30,
  confidence_level => 0.9
);

-- 3. Forecast by region
CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.forecast_by_region` AS
SELECT *
FROM AI.FORECAST(
  (SELECT date, region, SUM(emissions_kgco2) AS emissions_kgco2
   FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
   GROUP BY date, region
   ORDER BY date, region),
  timestamp_col    => 'date',
  data_col         => 'emissions_kgco2',
  id_cols          => ['region'],
  horizon          => 30,
  confidence_level => 0.9
);

-- 4. Forecast by service
CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.forecast_by_service` AS
SELECT *
FROM AI.FORECAST(
  (SELECT date, service, SUM(emissions_kgco2) AS emissions_kgco2
   FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
   GROUP BY date, service
   ORDER BY date, service),
  timestamp_col    => 'date',
  data_col         => 'emissions_kgco2',
  id_cols          => ['service'],
  horizon          => 30,
  confidence_level => 0.9
);

-- Quick sanity check: preview one forecast
SELECT * 
FROM `${PROJECT_ID}.carbon_demo.forecast_total`
LIMIT 20;
