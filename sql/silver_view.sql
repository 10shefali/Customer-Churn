-- === Silver layer: clean/typed view ===
USE WAREHOUSE WH_CHURN_XS;
USE DATABASE CHURN_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE VIEW TELCO_CHURN_SV AS
SELECT
  TRIM(TO_VARCHAR(customerID))                                                 AS customer_id,
  INITCAP(TRIM(TO_VARCHAR(gender)))                                            AS gender,
  COALESCE(TRY_TO_NUMBER(NULLIF(TRIM(TO_VARCHAR(SeniorCitizen)),'')),0)::INT   AS senior_citizen,
  IFF(UPPER(TRIM(TO_VARCHAR(Partner)))           = 'YES',1,0)                  AS has_partner,
  IFF(UPPER(TRIM(TO_VARCHAR(Dependents)))        = 'YES',1,0)                  AS has_dependents,
  TRY_TO_NUMBER(NULLIF(TRIM(TO_VARCHAR(tenure)),''))                           AS tenure,

  -- Normalize flags (treat 'No internet service' and blanks as 'No')
  CASE WHEN UPPER(TRIM(TO_VARCHAR(PhoneService)))     = 'YES' THEN 'Yes' ELSE 'No' END AS phone_service,
  CASE WHEN UPPER(TRIM(TO_VARCHAR(MultipleLines)))    = 'YES' THEN 'Yes' ELSE 'No' END AS multiple_lines,
  UPPER(TRIM(TO_VARCHAR(InternetService)))                                       AS internet_service,
  CASE WHEN UPPER(TRIM(TO_VARCHAR(OnlineSecurity)))   = 'YES' THEN 'Yes' ELSE 'No' END AS online_security,
  CASE WHEN UPPER(TRIM(TO_VARCHAR(OnlineBackup)))     = 'YES' THEN 'Yes' ELSE 'No' END AS online_backup,
  CASE WHEN UPPER(TRIM(TO_VARCHAR(DeviceProtection))) = 'YES' THEN 'Yes' ELSE 'No' END AS device_protection,
  CASE WHEN UPPER(TRIM(TO_VARCHAR(TechSupport)))      = 'YES' THEN 'Yes' ELSE 'No' END AS tech_support,
  CASE WHEN UPPER(TRIM(TO_VARCHAR(StreamingTV)))      = 'YES' THEN 'Yes' ELSE 'No' END AS streaming_tv,
  CASE WHEN UPPER(TRIM(TO_VARCHAR(StreamingMovies)))  = 'YES' THEN 'Yes' ELSE 'No' END AS streaming_movies,

  INITCAP(TRIM(TO_VARCHAR(Contract)))                                         AS contract_type,
  IFF(UPPER(TRIM(TO_VARCHAR(PaperlessBilling)))='YES',1,0)                     AS paperless_billing,
  INITCAP(TRIM(TO_VARCHAR(PaymentMethod)))                                     AS payment_method,

  TRY_TO_DOUBLE(NULLIF(TRIM(TO_VARCHAR(MonthlyCharges)),''))                   AS monthly_charges,
  TRY_TO_DOUBLE(NULLIF(TRIM(TO_VARCHAR(TotalCharges))  ,''))                   AS total_charges,

  IFF(UPPER(TRIM(TO_VARCHAR(Churn)))='YES',1,0)                                 AS churn_label
FROM CHURN_DB.BRONZE.TELCO_CHURN_BZ;

-- QA queries (optional to run after creating view)
-- SELECT COUNT(*) FROM TELCO_CHURN_SV;
-- SELECT churn_label, COUNT(*) FROM TELCO_CHURN_SV GROUP BY 1 ORDER BY 1;
-- SELECT COUNT(*) AS totalcharges_nulls FROM TELCO_CHURN_SV WHERE total_charges IS NULL;
