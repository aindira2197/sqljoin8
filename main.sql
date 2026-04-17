WITH sales AS (
    SELECT 
        c.name AS category,
        oi.discount,
        SUM(oi.quantity * oi.price) AS revenue,
        SUM(oi.quantity * oi.price * (1 - oi.discount)) AS discounted_revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.id
    JOIN categories c ON p.category_id = c.id
    GROUP BY c.name, oi.discount
),

category_totals AS (
    SELECT 
        category,
        SUM(revenue) AS total_revenue,
        SUM(discounted_revenue) AS total_discounted
    FROM sales
    GROUP BY category
),

best_discount AS (
    SELECT 
        *,
        RANK() OVER (PARTITION BY category ORDER BY discounted_revenue DESC) AS rnk
    FROM sales
)

SELECT 
    ct.category,
    ct.total_revenue,
    ct.total_discounted,
    (ct.total_discounted - ct.total_revenue) AS revenue_diff,
    bd.discount AS best_discount
FROM category_totals ct
LEFT JOIN best_discount bd 
    ON ct.category = bd.category AND bd.rnk = 1;
