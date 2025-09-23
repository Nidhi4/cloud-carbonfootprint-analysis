-- ===============================================================
-- Daily cost & emissions fact table
-- ===============================================================
CREATE OR REPLACE TABLE `copper-imprint-470906-e3.carbon_demo.daily_cost_emissions` AS
SELECT
  u.date,
  u.project_id,
  u.service,
  u.region,
  u.usage_amount,
  
  -- Cost
  u.usage_amount * sc.cost_per_unit AS cost_usd,
  
  -- Energy & emissions
  u.usage_amount * se.kwh_per_unit AS energy_kwh,
  ef.g_co2_per_kwh,
  (u.usage_amount * se.kwh_per_unit) * (ef.g_co2_per_kwh / 1000.0) AS emissions_kgco2
  
FROM `copper-imprint-470906-e3.carbon_demo.daily_usage` u
JOIN `copper-imprint-470906-e3.carbon_demo.service_energy_coefficients` se USING (service)
JOIN `copper-imprint-470906-e3.carbon_demo.service_cost_coefficients` sc USING (service, unit)
JOIN `copper-imprint-470906-e3.carbon_demo.emission_factors` ef USING (region);
