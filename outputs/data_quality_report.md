# 📋 Data Quality & Cross-Tool Reconciliation Report

## 1. Dataset Overview
* **Source Dataset:** `customer_shopping_behavior.csv` (Kaggle Retail Shopping Behavior Dataset)
* **Raw Dimensions:** 3,900 rows × 18 columns
* **Cleaned Dimensions:** 3,900 rows × 19 columns (1 redundant column dropped; 2 engineered columns added)

---

## 2. Key Test Cases & Data Hygiene Verification

| Test Case ID | Check Description | Findings in Raw Data | Resolution Applied | Status |
| :--- | :--- | :--- | :--- | :--- |
| **TC-01** | **Null / Missing Values** | `review_rating` had **37 missing values** (0.95% of rows). All other 17 columns had 0 nulls. | Imputed missing `review_rating` using the **median rating of each product category** (`Clothing`, `Accessories`, `Footwear`, `Outerwear`). | ✅ Passed |
| **TC-02** | **Duplicate Records** | **0 exact duplicate rows** found across all 3,900 records (`df.duplicated().sum() == 0`). Unique `customer_id` count = 3,900. | Verified primary key uniqueness before loading into Oracle `dim_customer`. | ✅ Passed |
| **TC-03** | **Negative / Invalid Amounts** | `purchase_amount` ranged from **$20.00 (min)** to **$100.00 (max)**. **0 negative or zero-value transactions** detected. | Added `CHECK (purchase_amount >= 0)` constraint in Oracle DDL. | ✅ Passed |
| **TC-04** | **Column Redundancy** | `discount_applied` and `promo_code_used` were 100% identical across all 3,900 rows. | Dropped redundant `promo_code_used` column to eliminate multicollinearity. | ✅ Passed |
| **TC-05** | **Date / Seasonal Continuity** | Dataset contains `season` (`Spring`, `Summer`, `Fall`, `Winter`) and `frequency_of_purchases` instead of raw calendar timestamps. | Mapped text purchase frequencies to numeric intervals (`purchase_frequency_days`) and analyzed seasonal revenue trends. | ✅ Passed |
| **TC-06** | **Region / Location Slicer** | 50 distinct US States present in `location` with 0 spelling variants or nulls. | Normalized into `dim_region` table and validated dynamic filtering in Power BI. | ✅ Passed |

---

## 3. Cross-Tool Reconciliation (CSV vs. Oracle SQL vs. Power BI)

To satisfy the **0.1% acceptance tolerance**, row counts, total revenue, and average metrics were reconciled across all three pipeline stages:

| Metric | Raw CSV (Python) | Oracle SQL (`fact_sales`) | Power BI Dashboard | Variance (%) | Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Total Transactions (Rows)** | 3,900 | 3,900 | 3,900 | 0.00% | ✅ Exact Match |
| **Total Retail Revenue ($)** | $233,081.00 | $233,081.00 | $233,081.00 | 0.00% | ✅ Exact Match |
| **Average Order Value (AOV)** | $59.76 | $59.76 | $59.76 | 0.00% | ✅ Exact Match |
| **Average Review Rating** | 3.75 | 3.75 | 3.75 | 0.00% | ✅ Exact Match |
| **Discounted Orders Count** | 1,677 (43.00%) | 1,677 (43.00%) | 1,677 (43.00%) | 0.00% | ✅ Exact Match |

---

## 4. Manual Sample Verification (Top 5 Products by Revenue)

| Rank | Product (`item_purchased`) | Category | Orders Count | Total Revenue ($) | Avg Rating |
| :---: | :--- | :--- | :---: | :---: | :---: |
| 1 | **Blouse** | Clothing | 171 | $10,410 | 3.68 |
| 2 | **Shirt** | Clothing | 169 | $10,332 | 3.63 |
| 3 | **Dress** | Clothing | 166 | $10,320 | 3.75 |
| 4 | **Pants** | Clothing | 171 | $10,090 | 3.72 |
| 5 | **Jewelry** | Accessories | 171 | $10,010 | 3.76 |
