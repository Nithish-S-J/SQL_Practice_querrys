WITH daily_sales AS (
    SELECT
        customer_key,
        CAST(order_date AS DATE) AS purchase_date,
        SUM(sales_amount) AS daily_revenue
    FROM gold.fact_sales
    GROUP BY customer_key, CAST(order_date AS DATE)
),
previous_purchase AS (
    SELECT
        *,
        LAG(purchase_date) OVER (
            PARTITION BY customer_key
            ORDER BY purchase_date
        ) AS previous_purchase_date
    FROM daily_sales
),
reactivation AS (
    SELECT
        customer_key,
        previous_purchase_date,
        purchase_date AS reactivation_date,
        DATEDIFF(DAY, previous_purchase_date, purchase_date) 
            AS inactive_days,
        daily_revenue AS reactivation_day_revenue
    FROM previous_purchase
)
SELECT *
FROM reactivation
WHERE inactive_days >= 90
ORDER BY customer_key, reactivation_date;
