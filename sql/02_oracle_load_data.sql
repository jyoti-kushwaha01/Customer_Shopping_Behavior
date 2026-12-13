-- ============================================================================
-- 02_oracle_load_data.sql
-- ETL Load from Staging Table (stg_customer_shopping) into Star Schema
-- ============================================================================

-- 1. Populate DIM_CUSTOMER
INSERT INTO dim_customer (
    customer_id, age, age_group, gender, subscription_status,
    previous_purchases, frequency_of_purchases, purchase_frequency_days
)
SELECT DISTINCT
    customer_id, age, age_group, gender, subscription_status,
    previous_purchases, frequency_of_purchases, purchase_frequency_days
FROM stg_customer_shopping;

-- 2. Populate DIM_PRODUCT
INSERT INTO dim_product (item_purchased, category, size_code, color)
SELECT DISTINCT
    item_purchased, category, size_code, color
FROM stg_customer_shopping;

-- 3. Populate DIM_REGION
INSERT INTO dim_region (location_state)
SELECT DISTINCT location
FROM stg_customer_shopping;

-- 4. Populate FACT_SALES via Joins
INSERT INTO fact_sales (
    customer_id, product_id, region_id, purchase_amount,
    review_rating, discount_applied, shipping_type, payment_method, season
)
SELECT
    s.customer_id,
    p.product_id,
    r.region_id,
    s.purchase_amount,
    s.review_rating,
    s.discount_applied,
    s.shipping_type,
    s.payment_method,
    s.season
FROM stg_customer_shopping s
JOIN dim_product p
  ON s.item_purchased = p.item_purchased
 AND s.category       = p.category
 AND NVL(s.size_code, 'NA') = NVL(p.size_code, 'NA')
 AND NVL(s.color, 'NA')     = NVL(p.color, 'NA')
JOIN dim_region r
  ON s.location = r.location_state;

COMMIT;

-- 5. Cross-Table Reconciliation Check (Must match 3,900 rows and $233,081)
SELECT
    (SELECT COUNT(*) FROM stg_customer_shopping) AS staging_rows,
    (SELECT COUNT(*) FROM fact_sales) AS fact_rows,
    (SELECT SUM(purchase_amount) FROM stg_customer_shopping) AS staging_revenue,
    (SELECT SUM(purchase_amount) FROM fact_sales) AS fact_revenue
FROM dual;
