-- ===============================================================
-- Create Analytics Views
-- ===============================================================
-- Purpose:
--   Provides aggregated views over daily_emissions for analysis
--   and as inputs to forecasting. These views simplify queries
--   by pre-aggregating emissions at different levels of granularity.
--
-- Views Created:
--   1. v_emissions_total
--        - Total emissions per day across all projects, services, regions.
--   2. v_emissions_by_project
--        - Daily emissions aggregated at project level.
--   3. v_emissions_by_region
--        - Daily emissions aggregated at region level.
--   4. v_emissions_by_service
--        - Daily emissions aggregated at service level.
--
-- Columns (common across views):
--   - date: calendar date
--   - emissions_kgco2: daily total emissions (kgCO₂)
--   - [dimension column]: grouping key (project_id, region, or service)
--
-- Notes:
--   - Views are lightweight; they do not store data, but provide
--     logical summaries for dashboards, analytics, and AI.FORECAST.
--   - These views are used to build forecast tables such as
--     forecast_total, forecast_by_region, etc.
-- ===============================================================

-- 1. Total Emissions (per day)
CREATE OR REPLACE VIEW `${PROJECT_ID}.carbon_demo.v_emissions_total` AS
SELECT 
  date,
  SUM(emissions_kgco2) AS emissions_kgco2
FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
GROUP BY date
ORDER BY date;

-- 2. Emissions by Project
CREATE OR REPLACE VIEW `${PROJECT_ID}.carbon_demo.v_emissions_by_project` AS
SELECT 
  date,
  project_id,
  SUM(emissions_kgco2) AS emissions_kgco2
FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
GROUP BY date, project_id
ORDER BY date;

-- 3. Emissions by Service
CREATE OR REPLACE VIEW `${PROJECT_ID}.carbon_demo.v_emissions_by_service` AS
SELECT 
  date,
  service,
  SUM(emissions_kgco2) AS emissions_kgco2
FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
GROUP BY date, service
ORDER BY date;

-- 4. Emissions by Region
CREATE OR REPLACE VIEW `${PROJECT_ID}.carbon_demo.v_emissions_by_region` AS
SELECT 
  date,
  region,
  SUM(emissions_kgco2) AS emissions_kgco2
FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
GROUP BY date, region
ORDER BY date;

-- Quick sanity check: preview total emissions view
SELECT * 
FROM `${PROJECT_ID}.carbon_demo.v_emissions_total`
LIMIT 20;