-- ===============================================================
-- Generate Daily Usage (Synthetic)
-- ===============================================================
-- Purpose:
-- This query generates realistic cloud usage data with multiple seasonality
-- and variation layers to mimic enterprise vs consumer workloads.
--
-- 1. Base usage:
--    - Each service has a baseline value 
--      (e.g. Compute ~50, Storage ~500, LoadBalancer ~5000).
--
-- 2. Annual seasonality:
--    - Applied using a sine wave (1 cycle per year, ±5% variation).
--    - Simulates natural usage fluctuations across the year.
--
-- 3. Weekend effects (service-specific):
--    - Enterprise workloads (Compute, BigQuery, GKE, Vertex AI) dip on weekends.
--    - Consumer workloads (LoadBalancers, Pub/Sub, Cloud Run, GenAI APIs) spike on weekends.
--    - Storage remains steady.
--
-- 4. End-of-month / end-of-quarter effects:
--    - Slight spike in the last few days of each month (~+10%).
--    - Stronger spike at the end of each quarter (~+20%).
--
-- 5. Regional holiday effects:
--    - India (asia-south1): Diwali (Nov 5–15) → consumer services spike, enterprise workloads dip.
--    - US (us-*): Thanksgiving & Black Friday (Nov 23–30) → retail/consumer services spike.
--    - Europe (europe-*): August summer dip (~-15%), December shopping spike (~+20%).
--    - SEA / China (asia-east*): Lunar New Year (Jan/Feb, first 20 days) → consumer services spike.
--
-- 6. Annual growth drift:
--    - Usage grows ~+50% steadily across the year to reflect organic cloud adoption growth.
--
-- 7. Random noise:
--    - ±5% random variation applied to all rows for realism.
--
-- 8. Project-level variation:
--    - Projects emphasize certain services differently:
--      * Analytics → heavy BigQuery + Storage
--      * Retail → heavy LoadBalancers, Pub/Sub, Functions
--      * ML Research → heavy Vertex AI + GenAI APIs
--      * Infra → heavy Compute, GKE, Cloud Run
--      * Finance → slightly more BigQuery
--
-- 9. Region-level variation:
--    - Regions emphasize certain services:
--      * India (asia-south1) → more LoadBalancers + Storage
--      * US East/Central → more BigQuery + Compute
--      * Europe North → more Vertex AI + GenAI
--      * Australia Southeast → more Storage
--
-- Expected table size:
--   rows = days (365) × projects (10) × services (10) × regions (9) = 328,500 rows
--
-- Output:
--   - daily_usage table with 328,500 rows
--     (365 days × 10 projects × 10 services × 9 regions).
--   - Columns: date, project_id, service, region, usage_amount.
-- ===============================================================

CREATE OR REPLACE TABLE `${PROJECT_ID}.carbon_demo.daily_usage` AS
WITH calendar AS (
  SELECT day AS date
  FROM UNNEST(GENERATE_DATE_ARRAY(
      DATE_SUB(CURRENT_DATE(), INTERVAL 364 DAY),  -- last 12 months
      CURRENT_DATE()
  )) AS day
),
grid AS (
  SELECT 
    p.project_id, 
    s.service, 
    r.region, 
    c.date
  FROM `${PROJECT_ID}.carbon_demo.projects` p
  CROSS JOIN `${PROJECT_ID}.carbon_demo.services` s
  CROSS JOIN `${PROJECT_ID}.carbon_demo.emission_factors` r
  CROSS JOIN calendar c
),
usage_sim AS (
  SELECT
    date,
    project_id,
    service,
    region,

    -- Base usage per service
    CASE service
      WHEN 'compute_engine'     THEN 50
      WHEN 'bigquery'           THEN 5
      WHEN 'cloud_storage'      THEN 500
      WHEN 'cloud_functions'    THEN 200
      WHEN 'pubsub'             THEN 1000
      WHEN 'cloud_run'          THEN 80
      WHEN 'vertex_ai'          THEN 20
      WHEN 'genai_api'          THEN 300
      WHEN 'gke'                THEN 40
      WHEN 'cloud_loadbalancer' THEN 5000
      ELSE 100
    END

    -- (A) yearly sine wave (1 full cycle per year, ±5%)
    * (1 + 0.05 * SIN(EXTRACT(DAYOFYEAR FROM date) * 2 * 3.141592653589793 / 365.0))

    -- (B) weekend adjustment (service-specific)
    * (
      CASE 
        WHEN EXTRACT(DAYOFWEEK FROM date) IN (1,7) THEN 
          CASE service
            -- enterprise dips
            WHEN 'compute_engine'   THEN 0.7
            WHEN 'bigquery'         THEN 0.7
            WHEN 'vertex_ai'        THEN 0.75
            WHEN 'gke'              THEN 0.7
            -- consumer spikes
            WHEN 'cloud_loadbalancer' THEN 1.2
            WHEN 'pubsub'             THEN 1.15
            WHEN 'genai_api'          THEN 1.1
            WHEN 'cloud_run'          THEN 1.1
            -- storage steady
            WHEN 'cloud_storage'      THEN 1.0
            ELSE 1.0
          END
        ELSE 1
      END
    )

    -- (C) end of month spike (reduced to +10%)
    * (CASE WHEN EXTRACT(DAY FROM date) > 27 THEN 1.10 ELSE 1 END)

    -- (D) end of quarter bigger spike (reduced to +20%)
    * (CASE WHEN MOD(EXTRACT(MONTH FROM date),3)=0 AND EXTRACT(DAY FROM date) > 27 THEN 1.20 ELSE 1 END)

    -- (E) regional holiday effects
    * (
      CASE
        -- India: Diwali (Nov 5–15)
        WHEN region = 'asia-south1' AND EXTRACT(MONTH FROM date)=11 
             AND EXTRACT(DAY FROM date) BETWEEN 5 AND 15
          THEN CASE service
                 WHEN 'cloud_loadbalancer' THEN 1.5
                 WHEN 'pubsub'             THEN 1.4
                 WHEN 'genai_api'          THEN 1.3
                 ELSE 0.8  -- enterprise dip
               END

        -- US: Thanksgiving / Black Friday (Nov 23–30)
        WHEN region LIKE 'us-%' AND EXTRACT(MONTH FROM date)=11 
             AND EXTRACT(DAY FROM date) BETWEEN 23 AND 30
          THEN CASE service
                 WHEN 'cloud_loadbalancer' THEN 1.6
                 WHEN 'pubsub'             THEN 1.5
                 ELSE 1.1
               END

        -- EU: August summer dip
        WHEN region LIKE 'europe-%' AND EXTRACT(MONTH FROM date)=8
          THEN 0.85

        -- EU: December shopping spike
        WHEN region LIKE 'europe-%' AND EXTRACT(MONTH FROM date)=12
          THEN 1.2

        -- SEA / China: Lunar New Year (Jan/Feb, first 20 days)
        WHEN region LIKE 'asia-east%' AND EXTRACT(MONTH FROM date) IN (1,2) 
             AND EXTRACT(DAY FROM date) < 20
          THEN 1.3

        ELSE 1
      END
    )

    -- (F) annual growth drift (+50% across the year)
    * (1 + (EXTRACT(DAYOFYEAR FROM date) / 365.0) * 0.5)

    -- (G) random noise (±5%)
    * (1 + (RAND() - 0.5) * 0.1)

    -- (H) project-level variation
    * (
      CASE project_id
        WHEN 'proj-analytics'   THEN CASE WHEN service IN ('bigquery','cloud_storage') THEN 1.5 ELSE 1.0 END
        WHEN 'proj-retail'      THEN CASE WHEN service IN ('cloud_loadbalancer','pubsub','cloud_functions') THEN 1.6 ELSE 1.0 END
        WHEN 'proj-mlresearch'  THEN CASE WHEN service IN ('vertex_ai','genai_api') THEN 1.8 ELSE 1.0 END
        WHEN 'proj-infra'       THEN CASE WHEN service IN ('compute_engine','gke','cloud_run') THEN 1.5 ELSE 1.0 END
        WHEN 'proj-finance'     THEN CASE WHEN service = 'bigquery' THEN 1.3 ELSE 1.0 END
        ELSE 1.0
      END
    )

    -- (I) region-level variation
    * (
      CASE region
        WHEN 'asia-south1'          THEN CASE WHEN service IN ('cloud_loadbalancer','cloud_storage') THEN 1.4 ELSE 1.0 END
        WHEN 'us-east1'             THEN CASE WHEN service = 'bigquery' THEN 1.4 ELSE 1.0 END
        WHEN 'us-central1'          THEN CASE WHEN service = 'compute_engine' THEN 1.3 ELSE 1.0 END
        WHEN 'europe-north1'        THEN CASE WHEN service IN ('vertex_ai','genai_api') THEN 1.5 ELSE 1.0 END
        WHEN 'australia-southeast1' THEN CASE WHEN service = 'cloud_storage' THEN 1.5 ELSE 1.0 END
        ELSE 1.0
      END
    )

    AS usage_amount

  FROM grid
)
SELECT * FROM usage_sim;

-- Quick sanity check: sample results
SELECT * 
FROM `${PROJECT_ID}.carbon_demo.daily_usage`
LIMIT 20;