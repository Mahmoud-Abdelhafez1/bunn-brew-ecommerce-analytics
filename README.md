# Bunn & Brew: E-Commerce Data Cleaning, SQL Modeling & Business Analytics

![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)
![Pandas](https://img.shields.io/badge/Pandas-Data%20Cleaning%20%26%20EDA-150458.svg)
![SQL Server](https://img.shields.io/badge/SQL%20Server-DDL%20%26%20Views-CC2927.svg)
![Matplotlib](https://img.shields.io/badge/Matplotlib%20%26%20Seaborn-Dashboards-orange.svg)

**Interactive Case Study:** [View on Portfolio Website](https://mahmoud-abdelhafez1.github.io/mahmoud-portfolio/projects/bunn-brew-analytics.html)

---

## 1. Project Overview
This end-to-end data analytics project cleans, validates, models, and visualizes order data for **Bunn & Brew**, an Egyptian specialty coffee and tea e-commerce store. Starting from a raw, manually logged dataset of **4,000** order records, the pipeline produces a validated dataset of **3,870** clean orders, loads it into a **Microsoft SQL Server** relational schema (`BunnBrewDB`), and delivers three executive Matplotlib/Seaborn dashboards.

## 2. Business Problem
Because early orders from Instagram DM, WhatsApp, and the web storefront were recorded manually, management lacked reliable visibility into true revenue, delivery fulfillment rates, promotional lift, and customer satisfaction. Dirty numeric strings, duplicate order references, missing governorates, and inconsistent billing calculations prevented accurate reporting.

## 3. Project Objectives
1. Audit the raw order dataset to catalog structural, formatting, and business-logic anomalies.
2. Build a reproducible **9-step Python data-cleaning pipeline** that standardizes and validates all 16 fields.
3. Quantify core commercial, operational, and customer-satisfaction KPIs.
4. Design a production-ready **SQL Server** database script (`BunnBrewDB`) with constraints, indexes, and analytical views.
5. Present actionable insights through three executive dashboards.

## 4. Dataset Description
- **Raw Dataset:** `data/bunn_brew_orders_dirty.csv` — `4,000` rows × `16` columns (synthetic e-commerce order dataset).
- **Cleaned Dataset:** `data/bunn_brew_orders_cleaned.csv` — `3,870` rows × `16` columns.
- **Key Fields:** `order_ref`, `order_datetime`, `customer_name`, `phone`, `governorate`, `address_note`, `order_channel`, `product_name`, `product_type`, `quantity`, `unit_price_egp`, `coupon_code`, `delivery_fee_egp`, `order_total_egp`, `delivery_status`, `customer_rating`.

## 5. Tools & Technologies
- **Python:** `pandas`, `numpy`, `re`, `datetime`
- **Visualization:** `matplotlib`, `seaborn`
- **Database:** Microsoft SQL Server / T-SQL (`sql/bunn_brew_database_and_load.sql`)
- **Environment:** Jupyter Notebook

## 6. Data Cleaning & Preparation
The notebook executes a structured **9-step cleaning pipeline**:
1. **Deduplication:** Removes exact and partial duplicate `order_ref` records (`4,000` → `3,870` unique orders).
2. **Governorate Imputation:** Infers missing governorates from address landmarks (e.g., Heliopolis, Sheikh Zayed).
3. **Text Standardization:** Normalizes governorate names, product categories, and customer names.
4. **Numeric Parsing:** Strips currency text (`EGP`, `جنيه`), converts Eastern Arabic numerals, and handles outliers in prices/quantities.
5. **Phone Standardization:** Formats Egyptian mobile numbers consistently.
6. **Timestamp Validation:** Parses mixed date formats (`YYYY-MM-DD`, `DD/MM/YYYY`, `DD-MM-YYYY`) and flags invalid/future dates.
7. **Categorical Normalization:** Standardizes `order_channel`, `coupon_code`, and `delivery_status` casing/labels.
8. **Financial Recalculation:** Recomputes line totals, coupon discounts, and free-shipping thresholds (`Subtotal >= 1,500 EGP`).
9. **Rating Validation:** Cleans `customer_rating` values (1–5 scale, delivered orders).

## 7. Analysis Process
- **Exploratory Audit:** Profiled schema, null counts, duplicates, and formatting anomalies.
- **Validation:** Verified post-cleaning totals, delivery statuses, and business rules.
- **Executive Dashboards:** Built three multi-panel analytical dashboards:
  1. *Financial & Commercial Performance* (revenue trend, channel share, category revenue, paid vs. free shipping AOV)
  2. *Operations, Logistics & Customer Experience* (fulfillment funnel, governorate distribution, hourly & weekday surges, CSAT)
  3. *Customer Behavior, Product Intelligence & Promotions* (top SKUs, coupon AOV lift, day×hour heatmap, basket multiplicity)

## 8. Key Findings
From the validated `3,870` clean orders:
- **Delivered Orders:** `3,115` orders (**80.5%** fulfillment rate)
- **Return Rate:** **6.2%** | **Cancellation Rate:** **5.1%**
- **Total Gross Revenue:** **EGP 12,032,473.50**
- **Net Realized Revenue:** **EGP 9,797,205.00**
- **Average Order Value (AOV):** **EGP 3,109.17**
- **Customer Satisfaction (CSAT):** **3.95 / 5.0**
- **Temporal & Channel Patterns:** Social commerce (Instagram & WhatsApp) drives major order volume, with late-night ordering peaks (`18:00–23:00`) and weekend surges on Friday and Saturday.

## 9. Business Recommendations
- **Enforce Structured Order Capture:** Replace free-text manual logging on Instagram/WhatsApp with validated checkout forms to eliminate duplicate refs and pricing errors.
- **Target Weekend & Evening Operations:** Align customer support and dispatch capacity with the `18:00–23:00` and Friday–Saturday demand peaks.
- **Promote Free-Shipping Thresholds & Bundles:** Leverage the `1,500 EGP` free-shipping threshold and cross-sell coffee beans/accessories to lift multi-item basket share.
- **Reduce Returns & Cancellations:** Audit the `11.3%` combined return/cancellation rate by confirming COD orders prior to dispatch.

## 10. Dashboard Preview

### Financial & Commercial Performance
![Financial & Commercial Performance](images/dashboard_1_financial_commercial.png)

### Operations, Logistics & Customer Experience
![Operations & Logistics](images/dashboard_2_operations_logistics.png)

### Customer Behavior & Product Intelligence
![Customer Behavior & Promotions](images/dashboard_3_customer_behavior.png)

## 11. Project Structure
```text
bunn-brew-ecommerce-analytics/
├── data/
│   ├── bunn_brew_orders_dirty.csv
│   └── bunn_brew_orders_cleaned.csv
├── images/
│   ├── dashboard_1_financial_commercial.png
│   ├── dashboard_2_operations_logistics.png
│   └── dashboard_3_customer_behavior.png
├── sql/
│   └── bunn_brew_database_and_load.sql
├── bunn_brew_end_to_end_analysis.ipynb
├── requirements.txt
├── .gitignore
└── README.md
```

## 12. How to Run the Project
1. Clone the repository:
   ```bash
   git clone https://github.com/Mahmoud-Abdelhafez1/bunn-brew-ecommerce-analytics.git
   cd bunn-brew-ecommerce-analytics
   ```
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Run `bunn_brew_end_to_end_analysis.ipynb` in Jupyter Notebook or VS Code.
4. *(Optional)* Execute `sql/bunn_brew_database_and_load.sql` in SQL Server Management Studio (SSMS) to create `BunnBrewDB` and load the cleaned data.

## 13. Data Sources & Acknowledgments
- Synthetic Egyptian specialty coffee & tea e-commerce dataset created for end-to-end data cleaning, SQL modeling, and analytics practice.
