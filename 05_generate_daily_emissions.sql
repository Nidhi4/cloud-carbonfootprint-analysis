-- ===============================================================
-- Generate Daily Emissions 
-- ===============================================================
-- Purpose:
--   Converts synthetic daily usage into estimated carbon emissions.
--   Each row from daily_usage is enriched with energy consumption
--   and CO₂ emissions based on service and regional factors.
--
-- Calculation Logic:
--   1. usage_amount (units) × kwh_per_unit (from service_energy_coefficients)
--        = energy_kwh
--   2. energy_kwh × g_co2_per_kwh (from emission_factors)
--        = emissions in grams
--   3. emissions grams / 1000
--        = emissions_kgco2 (final output)
--
-- Joins:
--   - daily_usage (per project × service × region × day usage)
--   - service_energy_coefficients (maps usage units → kWh)
--   - emission_factors (maps region → gCO₂/kWh)
--
-- Columns:
--   - date: calendar date
--   - project_id: project/tenant identifier
--   - service: cloud service name
--   - region: cloud region
--   - usage_amount: raw service usage units
--   - energy_kwh: estimated kWh consumed
--   - g_co2_per_kwh: regional carbon intensity
--   - emissions_kgco2: final CO₂ emissions in kilograms
--
-- Notes:
--   - Table size will equal daily_usage (328,500 rows).
--   - Partitioned by date, clustered by project_id, service, region.
-- ===============================================================

CREATE TABLE `${PROJECT_ID}.carbon_demo.daily_emissions`
PARTITION BY date
CLUSTER BY project_id, service, region AS
SELECT
  u.date,
  u.project_id,
  u.service,
  u.region,
  u.usage_amount,
  u.usage_amount * c.kwh_per_unit AS energy_kwh,
  ef.g_co2_per_kwh,
  (u.usage_amount * c.kwh_per_unit) * (ef.g_co2_per_kwh / 1000.0) AS emissions_kgco2
FROM `${PROJECT_ID}.carbon_demo.daily_usage` u
JOIN `${PROJECT_ID}.carbon_demo.service_energy_coefficients` c
  USING (service)
JOIN `${PROJECT_ID}.carbon_demo.emission_factors` ef
  USING (region);

-- Quick sanity check: sample results
SELECT * 
FROM `${PROJECT_ID}.carbon_demo.daily_emissions`
LIMIT 20;