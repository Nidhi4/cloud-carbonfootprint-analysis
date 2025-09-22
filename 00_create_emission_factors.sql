-- ===============================================================
-- Emission Factors Table
-- ===============================================================
-- Purpose:
--   Stores region-level carbon intensity values (gCO₂ per kWh).
--   These factors are used later to convert service energy
--   consumption into carbon emissions (kgCO₂).
--
-- Columns:
--   - region: Cloud region identifier (e.g., us-central1, asia-south1)
--   - g_co2_per_kwh: Average grams of CO₂ emitted per kWh
--   - source: Origin of the data (synthetic in this case)
--
-- Notes:
--   - Values are illustrative but preserve relative differences, designed
--     to mimic typical regional energy mixes (coal-heavy vs. renewable-heavy).
--   - Lower numbers indicate cleaner grids (e.g., Finland),
--     higher numbers indicate fossil-fuel-heavy grids (e.g., India).
--   - This table is referenced by daily_emissions to calculate
--     emissions_kgco2 from energy_kwh.
-- ===============================================================

-- Create emission_factors table
CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.emission_factors` (
  region STRING,
  g_co2_per_kwh FLOAT64,
  source STRING
);

-- Seed with synthetic values (illustrative only)
INSERT INTO `${PROJECT_ID}.carbon_demo.emission_factors` (region, g_co2_per_kwh, source)
VALUES
  -- Asia
  ('asia-south1',        708, 'synthetic'),   -- India (coal-heavy)
  ('asia-northeast1',    470, 'synthetic'),   -- Japan

  -- Americas
  ('us-central1',        386, 'synthetic'),   -- US Midwest
  ('us-east1',           410, 'synthetic'),   -- US East Coast
  ('southamerica-east1', 520, 'synthetic'),   -- Brazil

  -- Europe
  ('europe-west1',       280, 'synthetic'),   -- Ireland (renewable mix)
  ('europe-north1',      180, 'synthetic'),   -- Finland (hydro/nuclear heavy)

  -- Oceania
  ('australia-southeast1', 640, 'synthetic'), -- Sydney (coal-heavy)

  -- Middle East
  ('me-central1',        550, 'synthetic');   -- Qatar/UAE region

  -- Quick sanity check: list all factors
  SELECT * FROM `${PROJECT_ID}.carbon_demo.emission_factors`;