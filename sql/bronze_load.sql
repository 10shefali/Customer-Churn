-- === Bronze layer: raw table + COPY from internal stage ===
USE WAREHOUSE WH_CHURN_XS;
USE DATABASE CHURN_DB;
USE SCHEMA BRONZE;

-- Raw table mirroring CSV headers
CREATE OR REPLACE TABLE TELCO_CHURN_BZ (
  customerID STRING,
  gender STRING,
  SeniorCitizen STRING,       -- keep raw as STRING; cast later in Silver
  Partner STRING,
  Dependents STRING,
  tenure STRING,
  PhoneService STRING,
  MultipleLines STRING,
  InternetService STRING,
  OnlineSecurity STRING,
  OnlineBackup STRING,
  DeviceProtection STRING,
  TechSupport STRING,
  StreamingTV STRING,
  StreamingMovies STRING,
  Contract STRING,
  PaperlessBilling STRING,
  PaymentMethod STRING,
  MonthlyCharges STRING,
  TotalCharges STRING,
  Churn STRING
);

-- Upload your file in Snowsight to @CHURN_DB.ADMIN.STG_CHURN_INTERNAL
-- Recommended name: customer-churn.csv

-- COPY with tolerant error handling for dirty numeric fields
COPY INTO TELCO_CHURN_BZ
FROM @CHURN_DB.ADMIN.STG_CHURN_INTERNAL/customer-churn.csv
FILE_FORMAT = (FORMAT_NAME = CHURN_DB.ADMIN.FF_CSV_CHURN)
ON_ERROR = 'CONTINUE';

-- Quick checks
SELECT COUNT(*) AS rows_loaded FROM TELCO_CHURN_BZ;
SELECT * FROM TELCO_CHURN_BZ LIMIT 5;
