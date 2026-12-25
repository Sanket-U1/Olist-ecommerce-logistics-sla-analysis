-- =====================================================================
-- Olist E-Commerce — Logistics SLA & Customer Churn Impact Analysis
-- File: sql/vw_order_sla_analytics.sql
-- Purpose: Unified order-level analytical view consumed by Power BI
-- Database: PostgreSQL 17 (olist_ecommerce)
-- =====================================================================

CREATE OR REPLACE VIEW vw_order_sla_analytics AS
WITH item_agg AS (
    SELECT
        oi.order_id,
        COUNT(*) AS total_items,
        SUM(COALESCE(oi.price, 0)) AS order_gmv,
        SUM(COALESCE(oi.freight_value, 0)) AS total_freight,
        -- Pick the primary (first/highest-value) category per order
        (ARRAY_AGG(
            COALESCE(t.product_category_name_english, p.product_category_name, 'unknown')
            ORDER BY oi.price DESC NULLS LAST, oi.order_item_id ASC
        ))[1] AS primary_category
    FROM order_items oi
    LEFT JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
    GROUP BY oi.order_id
),
payment_agg AS (
    SELECT
        order_id,
        SUM(COALESCE(payment_value, 0)) AS total_paid
    FROM order_payments
    GROUP BY order_id
),
review_agg AS (
    SELECT
        order_id,
        AVG(review_score)::NUMERIC(4, 2) AS avg_review_score
    FROM order_reviews
    GROUP BY order_id
),
customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS customer_lifetime_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    COALESCE(co.customer_lifetime_orders, 1) AS customer_lifetime_orders,
    CASE
        WHEN COALESCE(co.customer_lifetime_orders, 1) > 1 THEN 1
        ELSE 0
    END AS is_repeat_customer,
    COALESCE(ia.primary_category, 'unknown') AS primary_category,
    COALESCE(ia.total_items, 0) AS total_items,
    COALESCE(ia.order_gmv, 0) AS order_gmv,
    COALESCE(ia.total_freight, 0) AS total_freight,
    COALESCE(pa.total_paid, 0) AS total_paid,
    ra.avg_review_score,
    -- Delay in whole days (positive = late, negative/zero = on-time/early)
    (o.order_delivered_customer_date::DATE - o.order_estimated_delivery_date::DATE) AS delay_days,
    CASE
        WHEN o.order_delivered_customer_date::DATE > o.order_estimated_delivery_date::DATE
            THEN 'Late'
        ELSE 'On-Time/Early'
    END AS sla_status
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN item_agg ia
    ON o.order_id = ia.order_id
LEFT JOIN payment_agg pa
    ON o.order_id = pa.order_id
LEFT JOIN review_agg ra
    ON o.order_id = ra.order_id
LEFT JOIN customer_orders co
    ON c.customer_unique_id = co.customer_unique_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL;