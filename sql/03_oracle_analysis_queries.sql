-- ============================================================================
-- 03_oracle_analysis_queries.sql
-- Oracle SQL Business Queries (Joins, GROUP BY, CTEs & Window Functions)
-- ============================================================================

-- Q1. Total revenue and order count by Gender (Star-Schema JOIN)
SELECT
    c.gender,
    COUNT(f.sale_id) AS total_orders,
    SUM(f.purchase_amount) AS total_revenue,
    ROUND(AVG(f.purchase_amount), 2) AS avg_order_value
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.gender
ORDER BY total_revenue DESC;

-- Q2. Customers who used a discount but spent above the overall average ($59.76)
SELECT
    f.customer_id,
    c.age_group,
    f.purchase_amount
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
WHERE f.discount_applied = 'Yes'
  AND f.purchase_amount >= (SELECT AVG(purchase_amount) FROM fact_sales)
ORDER BY f.purchase_amount DESC;

-- Q3. Top 10 Products by Total Revenue & Average Rating (Window Function RANK)
SELECT
    p.item_purchased,
    p.category,
    COUNT(f.sale_id) AS total_orders,
    SUM(f.purchase_amount) AS total_revenue,
    ROUND(AVG(f.review_rating), 2) AS avg_rating,
    RANK() OVER (ORDER BY SUM(f.purchase_amount) DESC) AS revenue_rank
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.item_purchased, p.category
ORDER BY total_revenue DESC
FETCH FIRST 10 ROWS ONLY;

-- Q4. Top 5 Highest-Rated Products (Oracle FETCH FIRST syntax)
SELECT
    p.item_purchased,
    ROUND(AVG(f.review_rating), 2) AS avg_product_rating
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.item_purchased
ORDER BY avg_product_rating DESC
FETCH FIRST 5 ROWS ONLY;

-- Q5. Average Purchase Amount: Standard vs. Express Shipping
SELECT
    f.shipping_type,
    COUNT(f.sale_id) AS total_orders,
    ROUND(AVG(f.purchase_amount), 2) AS avg_spend
FROM fact_sales f
WHERE f.shipping_type IN ('Standard', 'Express')
GROUP BY f.shipping_type
ORDER BY avg_spend DESC;

-- Q6. Subscribers vs. Non-Subscribers Spend & Revenue Share
SELECT
    c.subscription_status,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    ROUND(AVG(f.purchase_amount), 2) AS avg_spend,
    ROUND(SUM(f.purchase_amount), 2) AS total_revenue,
    ROUND(100 * SUM(f.purchase_amount) / SUM(SUM(f.purchase_amount)) OVER (), 2) AS revenue_share_pct
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.subscription_status
ORDER BY total_revenue DESC;

-- Q7. Top 5 Discount-Dependent Products (Highest % of discounted orders)
SELECT
    p.item_purchased,
    ROUND(100.0 * SUM(CASE WHEN f.discount_applied = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS discount_rate_pct
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.item_purchased
ORDER BY discount_rate_pct DESC
FETCH FIRST 5 ROWS ONLY;

-- Q8. Customer Segmentation (New, Returning, Loyal)
WITH customer_type AS (
    SELECT
        customer_id,
        previous_purchases,
        CASE
            WHEN previous_purchases = 1 THEN 'New'
            WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
            ELSE 'Loyal'
        END AS customer_segment
    FROM dim_customer
)
SELECT
    customer_segment,
    COUNT(*) AS number_of_customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS segment_share_pct
FROM customer_type
GROUP BY customer_segment
ORDER BY number_of_customers DESC;

-- Q9. Top 3 Most Purchased Products Within Each Category (DENSE_RANK / ROW_NUMBER)
WITH item_counts AS (
    SELECT
        p.category,
        p.item_purchased,
        COUNT(f.sale_id) AS total_orders,
        SUM(f.purchase_amount) AS category_item_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY p.category
            ORDER BY COUNT(f.sale_id) DESC, SUM(f.purchase_amount) DESC
        ) AS item_rank
    FROM fact_sales f
    JOIN dim_product p ON f.product_id = p.product_id
    GROUP BY p.category, p.item_purchased
)
SELECT item_rank, category, item_purchased, total_orders, category_item_revenue
FROM item_counts
WHERE item_rank <= 3
ORDER BY category, item_rank;

-- Q10. Regional & Seasonal Revenue Performance (Region Slicer & Trend Support)
SELECT
    r.location_state,
    f.season,
    COUNT(f.sale_id) AS total_orders,
    SUM(f.purchase_amount) AS total_revenue,
    SUM(SUM(f.purchase_amount)) OVER (PARTITION BY r.location_state) AS state_total_revenue
FROM fact_sales f
JOIN dim_region r ON f.region_id = r.region_id
GROUP BY r.location_state, f.season
ORDER BY state_total_revenue DESC, r.location_state, f.season;
