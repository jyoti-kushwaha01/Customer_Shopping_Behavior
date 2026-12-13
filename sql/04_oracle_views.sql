-- ============================================================================
-- 04_oracle_views.sql
-- Reusable Reporting Views for Power BI & Executive Verification
-- ============================================================================

-- 1. Executive KPI Summary View
CREATE OR REPLACE VIEW vw_sales_kpi_summary AS
SELECT
    COUNT(f.sale_id) AS total_orders,
    COUNT(DISTINCT f.customer_id) AS total_customers,
    SUM(f.purchase_amount) AS total_revenue,
    ROUND(AVG(f.purchase_amount), 2) AS avg_order_value,
    ROUND(AVG(f.review_rating), 2) AS avg_review_rating,
    ROUND(100.0 * SUM(CASE WHEN f.discount_applied = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS discount_usage_pct
FROM fact_sales f;

-- 2. Top Products Ranked View
CREATE OR REPLACE VIEW vw_top_products_ranked AS
SELECT
    p.category,
    p.item_purchased,
    COUNT(f.sale_id) AS total_orders,
    SUM(f.purchase_amount) AS total_revenue,
    ROUND(AVG(f.review_rating), 2) AS avg_rating,
    RANK() OVER (ORDER BY SUM(f.purchase_amount) DESC) AS overall_revenue_rank,
    DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(f.purchase_amount) DESC) AS category_rank
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category, p.item_purchased;

-- 3. Regional & Demographic Performance View
CREATE OR REPLACE VIEW vw_regional_performance AS
SELECT
    r.location_state,
    c.age_group,
    c.gender,
    c.subscription_status,
    f.season,
    COUNT(f.sale_id) AS orders_count,
    SUM(f.purchase_amount) AS revenue_usd,
    ROUND(AVG(f.review_rating), 2) AS avg_rating
FROM fact_sales f
JOIN dim_region r   ON f.region_id = r.region_id
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY r.location_state, c.age_group, c.gender, c.subscription_status, f.season;
