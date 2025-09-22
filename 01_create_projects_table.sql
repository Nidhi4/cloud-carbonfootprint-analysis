-- ===============================================================
-- Projects Lookup Table
-- ===============================================================
-- Purpose:
--   Provides a catalog of synthetic cloud projects (tenants).
--   Each project_id represents a logical cloud account or business unit.
--   This table is cross-joined with services and regions to generate
--   daily usage data.
--
-- Columns:
--   - project_id: Unique identifier for the project (string key).
--   - owner: The owning team or department (illustrative labels).
--
-- Notes:
--   - 10 synthetic projects are included to represent different
--     organizational functions (e.g., retail, finance, R&D).
--   - Each project is assumed to consume all services across all regions.
--   - Combined with daily_usage, this allows simulation of multi-tenant
--     emissions and forecasts.
-- ===============================================================

-- Create projects lookup table
CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.projects` (
  project_id STRING,
  owner STRING
);

-- Insert multiple simulated projects
INSERT INTO `${PROJECT_ID}.carbon_demo.projects` (project_id, owner)
VALUES
  ('proj-retail',       'Retail Analytics Team'),
  ('proj-analytics',    'Central Data Team'),
  ('proj-app',          'Customer App Team'),
  ('proj-marketing',    'Digital Marketing'),
  ('proj-mlresearch',   'AI/ML Research Group'),
  ('proj-infra',        'Cloud Infrastructure'),
  ('proj-finance',      'Finance & Risk'),
  ('proj-hr',           'HR & People Analytics'),
  ('proj-sales',        'Sales Operations'),
  ('proj-support',      'Customer Support Tools');

-- Quick sanity check: list all projects
SELECT * FROM `${PROJECT_ID}.carbon_demo.projects`;
