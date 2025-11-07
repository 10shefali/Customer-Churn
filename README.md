
# 🧊 Customer Churn Analytics Pipeline on Snowflake + Power BI

## 🎯 Project Overview
An end-to-end data engineering & analytics workflow built on **Snowflake**, featuring data ingestion, transformation, and visualization through **Power BI**.

The goal is to identify and analyze churn patterns using the Kaggle Telco Customer Churn dataset, applying the **Bronze → Silver → Gold** architecture inside Snowflake.

---

## 🧠 Architecture
**Tools & Technologies**
- Snowflake (Warehouses, Stages, Tasks, Streams)
- SQL for ETL
- Power BI for Dashboarding
- Snowflake Tasks for automation
- GitHub for documentation & version control

**Data Flow**

1. **Bronze layer** – Raw CSV ingested via internal stage  
2. **Silver layer** – Cleaned & typed view (`telco_churn_sv`)  
3. **Gold layer** – Aggregated & modeled tables for BI  
4. **Power BI** – Connects directly to Snowflake GOLD schema for live dashboards  
5. **Snowflake Task** – Nightly refresh of feature tables  

---

## 🧮 Key SQL Objects
| Layer | Object | Purpose |
|-------|---------|----------|
| Bronze | `telco_churn_bz` | Raw ingestion table |
| Silver | `telco_churn_sv` | Cleansed typed view |
| Gold | `customer_churn_features` | Modeled dataset |
| Gold | `vw_churn_summary` | Aggregated churn KPIs |
| Gold | `vw_customer_risk` | Customer-level risk segments |
| Gold | `t_build_features` | Automated nightly rebuild task |

---

## 📊 Dashboard Highlights
Power BI visualizations built on `GOLD` views:
- **Churn Rate by Contract Type**
- **Churn Rate by Tenure Band**
- **Customer Risk Distribution**
- **Top High-Risk Customers**

Each visual updates with a single refresh, pulling live data from Snowflake.

---

## ⚙️ Automation
A Snowflake **Task** runs nightly:
```sql
EXECUTE TASK CHURN_DB.GOLD.t_build_features;

## 📈 Insights
- Month-to-Month contracts have the highest churn (~42%)
- Longer contracts significantly reduce churn
- Early-tenure customers show higher churn probability
- Average churner monthly charge ≈ £75 vs £60 for non-churners
