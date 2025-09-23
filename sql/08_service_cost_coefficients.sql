-- ===============================================================
-- Service Cost Coefficients (synthetic)
-- ===============================================================
-- Purpose: Attach a $ cost per unit of usage for each service.
-- This lets us calculate cost, emissions, and tradeoffs.

CREATE OR REPLACE TABLE `copper-imprint-470906-e3.carbon_demo.service_cost_coefficients` (
  service STRING,
  unit STRING,
  cost_per_unit FLOAT64,   -- USD per unit
  notes STRING
);

INSERT INTO `copper-imprint-470906-e3.carbon_demo.service_cost_coefficients`
  (service, unit, cost_per_unit, notes)
VALUES
  ('compute_engine',   'vm_hours',        0.05,   '≈ $0.05 per VM-hour'),
  ('bigquery',         'tb_processed',    5.00,   '≈ $5 per TB scanned'),
  ('cloud_storage',    'gb_months',       0.02,   '≈ $0.02 per GB-month'),
  ('cloud_functions',  'invocations',     0.000002, '≈ $0.20 per million calls'),
  ('pubsub',           'messages',        0.000001, '≈ $1 per million messages'),
  ('cloud_run',        'container_hours', 0.10,   '≈ $0.10 per container-hour'),
  ('vertex_ai',        'training_hours',  2.00,   '≈ $2 per training-hour'),
  ('genai_api',        'tokens',          0.00002,'≈ $20 per million tokens'),
  ('gke',              'node_hours',      0.07,   '≈ $0.07 per node-hour'),
  ('cloud_loadbalancer','requests',       0.0000005,'≈ $0.50 per million requests');
