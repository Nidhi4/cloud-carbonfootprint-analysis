-- ===============================================================
-- Services Lookup Table
-- ===============================================================
-- Purpose:
--   Provides a catalog of synthetic cloud services with their units
--   of measurement. Each service entry is later cross-joined with
--   projects and regions to simulate daily usage.
--
-- Columns:
--   - service: Unique service identifier (string key).
--   - unit: Metric unit representing service usage (e.g., vm_hours, gb_months).
--   - description: Human-readable description of what the metric represents.
--
-- Notes:
--   - 10 core services are included, spanning compute, storage, AI/ML,
--     messaging, networking, and orchestration.
--   - Units are chosen to reflect realistic billing/usage metrics for
--     each service.
--   - These services are the basis for usage_amount calculations
--     in daily_usage and emissions in daily_emissions.
-- ===============================================================

-- Create services lookup table 
CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.services` (
  service STRING,
  unit STRING,
  description STRING
);

-- Seed services with units
INSERT INTO `${PROJECT_ID}.carbon_demo.services` (service, unit, description)
VALUES
  -- Core services
  ('compute_engine',   'vm_hours',       'Virtual machine usage in hours'),
  ('bigquery',         'tb_processed',   'Data scanned by queries (terabytes)'),
  ('cloud_storage',    'gb_months',      'Storage consumption in GB-months'),
  
  -- Serverless / messaging
  ('cloud_functions',  'invocations',    'Number of serverless function calls'),
  ('pubsub',           'messages',       'Pub/Sub messages processed'),
  ('cloud_run',        'container_hours','Hours of containerized workloads'),
  
  -- AI / ML
  ('vertex_ai',        'training_hours', 'ML model training compute time'),
  ('genai_api',        'tokens',         'Generative AI token usage'),
  
  -- Containers / orchestration
  ('gke',              'node_hours',     'Kubernetes Engine node usage'),
  
  -- Networking
  ('cloud_loadbalancer','requests',      'Requests served by load balancer');

-- Quick sanity check: list all services
SELECT * FROM `${PROJECT_ID}.carbon_demo.services`;

