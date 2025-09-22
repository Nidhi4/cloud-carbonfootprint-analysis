-- ===============================================================
-- Service Energy Coefficients
-- ===============================================================
-- Purpose:
--   Provides conversion factors from service usage units to
--   estimated energy consumption (kWh).
--   This table links each service to its typical energy intensity,
--   enabling calculation of energy_kwh in daily_emissions.
--
-- Columns:
--   - service: Service identifier (must align with services.service).
--   - unit: Unit of measurement (mirrors services.unit).
--   - kwh_per_unit: Estimated kWh consumed per unit of usage.
--   - notes: Context or assumptions behind the coefficient.
--
-- Notes:
--   - Values are synthetic but designed to be realistic for common
--     cloud workloads.
--   - Compute/containers have higher kWh/unit (heavier workloads).
--   - Messaging/serverless have very small coefficients (lightweight).
--   - Storage has a small but steady kWh/GB-month (always-on cooling/power).
--   - AI/ML workloads (Vertex AI, GenAI API) are modeled as energy-intensive.
--   - This table is joined with daily_usage to compute energy_kwh
--     before applying emission factors.
-- ===============================================================

CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.service_energy_coefficients` (
  service STRING,
  unit STRING,            -- mirrors services.unit
  kwh_per_unit FLOAT64,   -- conversion to energy
  notes STRING
);

INSERT INTO `${PROJECT_ID}.carbon_demo.service_energy_coefficients`
  (service, unit, kwh_per_unit, notes)
VALUES
  -- Compute & containers
  ('compute_engine',   'vm_hours',        0.50,  'Assume ~0.5 kWh per VM-hour (shared host power, avg load)'),
  ('gke',              'node_hours',      0.60,  'Slightly higher per node-hour for k8s control/overhead'),
  ('cloud_run',        'container_hours', 0.40,  'Serverless containers, somewhat lower than VMs'),

  -- Data & analytics
  ('bigquery',         'tb_processed',    2.00,  'Rough kWh per TB scanned (IO + CPU in DC)'),
  ('cloud_storage',    'gb_months',       0.001, 'Storage energy per GB-month including cooling'),

  -- Serverless / messaging / networking
  ('cloud_functions',  'invocations',     0.0001,'Tiny per invocation compute'),
  ('pubsub',           'messages',        0.00001,'Tiny per message brokered'),
  ('cloud_loadbalancer','requests',       0.000001,'Per request edge+LB processing'),

  -- AI / GenAI
  ('vertex_ai',        'training_hours',  2.50,  'Training is energy-heavy (varies widely with HW)'),
  ('genai_api',        'tokens',          0.00002,'Per token inference energy (very rough)');

-- Quick sanity check: sample results
SELECT * FROM `${PROJECT_ID}.carbon_demo.service_energy_coefficients`;