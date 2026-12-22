WITH daily_purchases AS
(
    SELECT DISTINCT
        customer_key,
        CAST(order_date AS DATE) AS purchase_date
    FROM gold.fact_sales
),
numbered_dates AS
(
    SELECT
        customer_key,
        purchase_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_key
            ORDER BY purchase_date
        ) AS rn
    FROM daily_purchases
),
grouped_dates AS
(
    SELECT
        customer_key,
        purchase_date,
        DATEADD(DAY, -CAST(rn AS INT), purchase_date) AS streak_group
    FROM numbered_dates
)
SELECT
    customer_key,
    MIN(purchase_date) AS streak_start_date,
    MAX(purchase_date) AS streak_end_date,
    COUNT(*) AS consecutive_days
FROM grouped_dates
GROUP BY
    customer_key,
    streak_group
HAVING COUNT(*) >= 3
ORDER BY
    customer_key,
    streak_start_date;
