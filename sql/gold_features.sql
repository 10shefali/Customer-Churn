-- === Gold layer: curated table + BI views ===
USE WAREHOUSE WH_CHURN_XS;
USE DATABASE CHURN_DB;
USE SCHEMA GOLD;

-- Denormalized feature table for BI & modeling
CREATE OR REPLACE TABLE CUSTOMER_CHURN_FEATURES AS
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

-- Summary view (for % churn by segment)
CREATE OR REPLACE VIEW VW_CHURN_SUMMARY AS
SELECT
  contract_type,
  tenure_band,
  AVG(churn_label) AS churn_rate,
  COUNT(*)        AS customers
FROM CUSTOMER_CHURN_FEATURES
GROUP BY 1,2;

-- Customer-level risk proxy via segment average
CREATE OR REPLACE VIEW VW_CUSTOMER_RISK AS
SELECT
  f.*,
  AVG(churn_label) OVER (PARTITION BY contract_type, tenure_band) AS segment_churn_rate,
  CASE
    WHEN AVG(churn_label) OVER (PARTITION BY contract_type, tenure_band) >= 0.35 THEN 'High'
    WHEN AVG(churn_label) OVER (PARTITION BY contract_type, tenure_band) >= 0.20 THEN 'Medium'
    ELSE 'Low'
  END AS risk_band
FROM CUSTOMER_CHURN_FEATURES f;

-- Quick checks
-- SELECT COUNT(*) FROM CUSTOMER_CHURN_FEATURES;
-- SELECT * FROM VW_CHURN_SUMMARY ORDER BY churn_rate DESC;
-- SELECT risk_band, COUNT(*) FROM VW_CUSTOMER_RISK GROUP BY 1 ORDER BY 2 DESC;
