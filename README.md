# Olist E-Commerce — Logistics SLA & Customer Churn Impact Analysis

An end-to-end data analytics project evaluating how delivery delays impact customer satisfaction, review scores, and revenue exposure across ~96,000 Brazilian e-commerce orders (2016–2018).

## Tech Stack
- **Database & ETL:** PostgreSQL 17, pgAdmin 4 (9-table relational schema, analytical view `vw_order_sla_analytics`)
- **Analysis & Statistics:** Python (Pandas, NumPy, SciPy/Statsmodels in Jupyter Notebook) — hypothesis testing & revenue-at-risk analysis
- **BI & Visualization:** Power BI Desktop (custom DAX measures, calculated columns, interactive executive dashboard)

## Executive Dashboard Overview
![Dashboard Screenshot](assets/page1_executive_dashboard.png)

### Key Metrics (2016–2018)
| Metric | Value | Business Context |
| :--- | :--- | :--- |
| **Total Orders** | **96K** | Delivered e-commerce orders analyzed across Brazil |
| **Late Delivery Rate** | **8.11%** | Orders delivered past the estimated SLA date |
| **Avg Review Score** | **4.16 / 5.0** | Overall customer satisfaction baseline |
| **Total GMV** | **R$ 13.22M** | Gross merchandise value across fulfilled orders |
| **Late GMV Exposure** | **R$ 1.16M** | ~8.8% of total revenue tied to SLA breaches |

## Project Architecture & Workflow
1. **Relational Data Modeling (PostgreSQL):**
   - Designed normalized tables for the 9-file Kaggle Olist dataset (`orders`, `order_items`, `order_payments`, `order_reviews`, `customers`, `products`, `sellers`, `geolocation`, `product_category_name_translation`).
   - Built a unified analytical view (`vw_order_sla_analytics`) calculating delivery delay days, SLA breach flags, and order-level revenue.
2. **Statistical Analysis (Python):**
   - Validated the relationship between delivery delays and customer review drop-offs using hypothesis testing.
   - Quantified revenue-at-risk (`R$ 1.16M`) tied to late deliveries and identified high-breach product categories.
3. **Executive BI Reporting (Power BI):**
   - Modeled DAX KPIs for **Total Orders**, **Late Delivery Rate %**, **Avg Review Score**, **Total GMV**, and **Late GMV Exposure**.
   - Created dynamic slicers (`Order Period`, `Customer State`), monthly seasonality trendlines, SLA status breakdown, top breached categories, and a Brazil-anchored geographic map (`customer_state_br`).

## Key Insights
- **Revenue Risk:** Roughly **8.11%** of orders breached delivery SLAs, putting **R$ 1.16M** in GMV at risk of churn and negative brand sentiment.
- **Seasonality & Bottlenecks:** Monthly late-delivery spikes correlate closely with peak volume windows, highlighting capacity constraints in specific fulfillment periods.
- **Category & Regional Variance:** A concentrated set of product categories and states drive a disproportionate share of late deliveries, giving ops teams clear targets for carrier renegotiation and safety-stock buffering.

## How to Run Locally
1. Download the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and place CSVs in `data/raw/`.
2. Run the SQL schema and view scripts in PostgreSQL (`sql/schema.sql`, `sql/vw_order_sla_analytics.sql`).
3. Open and execute `notebooks/olist_sla_analysis.ipynb` for statistical testing.
4. Open `dashboard/olist_logistics_sla.pbix` in Power BI Desktop and refresh the PostgreSQL connection.
