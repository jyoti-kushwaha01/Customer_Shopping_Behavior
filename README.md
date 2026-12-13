# 🛍️ Customer Shopping Behavior & Sales Performance Dashboard

![Python](https://img.shields.io/badge/Python-3.x-blue?logo=python&logoColor=white)
![Oracle SQL](https://img.shields.io/badge/Oracle%20SQL-Star%20Schema%20%26%20Views-red?logo=oracle&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Interactive%20Dashboard-yellow?logo=powerbi&logoColor=black)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)

## 📌 Project Overview & Business Problem
A retail enterprise wants to evaluate its sales performance and customer shopping behavior across **50 US states**, **4 product categories**, and **25 products** to improve revenue, discount efficiency, and subscription conversion. This end-to-end data analytics project processes **3,900 transactions ($233,081 total revenue)** using **Python (`pandas`)**, **Oracle SQL (Star Schema, Joins, Window Functions & Views)**, and **Microsoft Power BI**.

**Core Business Question:**  
> *"How can the company leverage consumer shopping data to identify top-performing products and regions, optimize discount policies, and convert repeat buyers into long-term subscribers?"*

---

## 📂 Repository Structure
```text
├── data/
│   └── customer_shopping_behavior.csv             # Raw Kaggle dataset (3,900 rows, 18 columns)
├── python/
│   └── Customer_Shopping_Behavior_Analysis.ipynb  # Data cleaning, null imputation, feature engineering & DB load
├── sql/
│   ├── 01_oracle_ddl_schema.sql                   # Oracle Star-Schema DDL (Staging, Fact & Dimension tables)
│   ├── 02_oracle_load_data.sql                    # ETL load scripts & cross-table reconciliation checks
│   ├── 03_oracle_analysis_queries.sql             # 10 Oracle SQL queries (Joins, GROUP BY, CTEs & Window Functions)
│   └── 04_oracle_views.sql                        # Analytical views for Power BI reporting
├── powerbi/
│   └── customer_behavior_dashboard.pbix           # Interactive Power BI dashboard with KPIs, slicers & drill-down
├── docs/
│   ├── Business_Problem_Document.pdf              # Problem statement & project scope
│   ├── Customer_Shopping_Behavior_Analysis.pdf    # Full analytical report with SQL query outputs
│   ├── Customer_Shopping_Behavior.pptx            # Executive presentation deck
│   ├── data_quality_report.md                     # Test case logs & CSV-vs-Oracle-vs-Power BI reconciliation
│   └── star_schema_diagram.png                    # Star-Schema ER diagram
└── README.md                                      # Project documentation & setup guide
```

---

## 🗄️ Data Architecture (Star Schema)
To support scalable analytical querying and clean Power BI modeling, the dataset is structured into a Star Schema (`docs/star_schema_diagram.png`):
* **Fact Table:** `FACT_SALES` (`sale_id`, `customer_id`, `product_id`, `region_id`, `purchase_amount`, `review_rating`, `discount_applied`, `shipping_type`, `payment_method`, `season`)
* **Dimension Tables:** `DIM_CUSTOMER`, `DIM_PRODUCT`, `DIM_REGION`

---

## 📐 KPI Definitions
| KPI Name | Formula / Definition | Verified Value |
| :--- | :--- | :---: |
| **Total Retail Revenue** | `SUM(purchase_amount)` across all valid transactions | **$233,081** |
| **Total Customer Orders** | `COUNT(sale_id)` / `COUNT(DISTINCT customer_id)` | **3,900** |
| **Average Order Value (AOV)** | `Total Retail Revenue / Total Orders` | **$59.76** |
| **Average Review Rating** | `AVG(review_rating)` post category-median imputation | **3.75 / 5.00** |
| **Discount Usage Rate (%)** | `(Orders with discount_applied = 'Yes' / Total Orders) × 100` | **43.00%** |

---

## 🛠️ End-to-End Workflow & Methodology

### 1. Data Cleaning & Feature Engineering (Python)
* **Missing Value Imputation:** Imputed **37 missing values** in `review_rating` using the median rating of each respective product category.
* **Standardization & Deduplication:** Converted all column names to `snake_case`, verified **0 duplicate rows** and **0 negative purchase amounts**, and dropped the redundant `promo_code_used` column.
* **Feature Engineering:** Created `age_group` quartiles (`Young Adult`, `Adult`, `Middle-aged`, `Senior`) and mapped purchase frequencies into numeric `purchase_frequency_days`.

### 2. Relational Modeling & Business Analysis (Oracle SQL)
* Built normalized Fact and Dimension tables (`01_oracle_ddl_schema.sql`) with Primary/Foreign Key constraints and check rules.
* Executed 10 analytical queries (`03_oracle_analysis_queries.sql`) using `JOIN`, `GROUP BY`, `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, and `SUM() OVER(...)` window functions, plus reusable reporting views (`04_oracle_views.sql`).

### 3. Interactive Visualization (Power BI)
* **KPI Cards (5):** Total Revenue (`$233,081`), Total Customers (`3,900`), Average Order Value (`$59.76`), Average Review Rating (`3.75`), and Discount Usage Rate (`43.00%`).
* **Interactive Slicers:** `Location (State/Region)`, `Subscription Status`, `Gender`, `Category`, and `Shipping Type`.
* **Visuals & Drill-Down:** Category $
ightarrow$ Product (`item_purchased`) drill-down, Top 10 Products by Revenue, Regional/State performance, Seasonal trend breakdown, and Age Group cohort charts.

---

## 💡 Key Insights & Strategic Recommendations

| Area | Key Finding | Strategic Action |
| :--- | :--- | :--- |
| **Subscription Gap** | Only **27.0% (1,053)** of customers are subscribed; **2,518 repeat buyers (>5 orders)** remain unsubscribed. | Launch milestone subscription perks at the 5th purchase to convert unsubscribed repeat shoppers. |
| **Category & Top Products** | **Clothing ($104,264)** and **Accessories ($74,200)** drive **76.6%** of revenue; *Blouse* ($10,410) and *Shirt* ($10,332) lead product sales. | Prioritize inventory allocation and seasonal campaigns around top-performing Clothing & Accessories SKUs. |
| **Discount Dependency** | *Hats* (50.0%) and *Sneakers* (49.7%) rely heavily on markdowns, while 839 discount users still spend above the $59.76 AOV. | Replace flat discounts with minimum-spend bundles to protect gross margins. |
| **Shipping & Demographics** | **Young Adults (18–31)** generate the highest revenue (**$62,143**), and **Express Shipping** users spend more (**$60.48** vs. **$58.46**). | Feature top-rated hero items (*Gloves* 3.86★, *Sandals* 3.84★) with free Express Shipping thresholds. |

---

## 🎥 Project Demo Video
* **Walkthrough Video:** (https://drive.google.com/file/d/1ENHPiSKj1nmjLzEIqNtW2ZZltjj24SUB/view?usp=sharing) *(Covers Python cleaning notebook, Oracle SQL queries/views, and live Power BI slicer & drill-down walkthrough)*

---

## ⚙️ How to Run This Project
1. **Clone the Repository:**
   ```bash
   git clone https://github.com/jyoti-kushwaha01/Customer_Shopping_Behavior.git
   cd Customer_Shopping_Behavior
   ```
2. **Run Python Cleaning & EDA:**
   * Open `python/Customer_Shopping_Behavior_Analysis.ipynb` and run all cells (`pip install pandas sqlalchemy`).
3. **Execute Oracle SQL Scripts:**
   * Run `sql/01_oracle_ddl_schema.sql`, `sql/02_oracle_load_data.sql`, `sql/03_oracle_analysis_queries.sql`, and `sql/04_oracle_views.sql` in **Oracle SQL Developer**.
4. **Open Power BI Dashboard:**
   * Open `powerbi/customer_behavior_dashboard.pbix` in **Microsoft Power BI Desktop**.
