-- === Workflow automation: nightly rebuild of GOLD features ===
USE DATABASE CHURN_DB;

-- Task runs daily at 02:00 Europe/London on the XS warehouse
CREATE OR REPLACE TASK GOLD.T_BUILD_FEATURES
  WAREHOUSE = WH_CHURN_XS
  SCHEDULE  = 'USING CRON 0 2 * * * Europe/London'
AS
CREATE OR REPLACE TABLE CHURN_DB.GOLD.CUSTOMER_CHURN_FEATURES AS
SELECT
  customer_id,
  gender,
  senior_citizen,
  has_partner,
  has_dependents,
  tenure,
  CASE
    WHEN tenure < 6  THEN '00–05'
    WHEN tenure < 12 THEN '06–11'
    WHEN tenure < 24 THEN '12–23'
    WHEN tenure < 48 THEN '24–47'
    ELSE '48+'
  END AS tenure_band,
  internet_service,
  contract_type,
  paperless_billing,
  payment_method,
  monthly_charges,
  total_charges,
  churn_label,
  ROUND(monthly_charges, 0) AS monthly_bucket
FROM CHURN_DB.SILVER.TELCO_CHURN_SV;

-- Enable task
ALTER TASK GOLD.T_BUILD_FEATURES RESUME;

-- Run once now to test (optional)
-- EXECUTE TASK GOLD.T_BUILD_FEATURES;

-- Inspect task status/history (optional)
-- SHOW TASKS IN SCHEMA CHURN_DB.GOLD;
-- SELECT * FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY())
--   WHERE NAME = 'T_BUILD_FEATURES' ORDER BY SCHEDULED_TIME DESC;
