
/* Using gold.fact_sales, identify the highest-revenue customers who collectively contribute to the first 80% of overall sales revenue.
Expected output
- customer_key
- customer_revenue
- total_revenue
- revenue_contribution_pct
- cumulative_revenue
- cumulative_revenue_pct */



WITH customer_sales AS (
    SELECT
        customer_key,
        SUM(sales_amount) AS customer_revenue
    FROM gold.fact_sales
    GROUP BY customer_key
),
revenue_analysis AS (
    SELECT
        customer_key,
        customer_revenue,
        SUM(customer_revenue) OVER () AS total_revenue,
        SUM(customer_revenue) OVER (
            ORDER BY customer_revenue DESC, customer_key
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue
    FROM customer_sales
),
final_cte AS (
    SELECT
        *,
        100.0 * customer_revenue /
            NULLIF(total_revenue, 0) AS revenue_contribution_pct,
        100.0 * cumulative_revenue /
            NULLIF(total_revenue, 0) AS cumulative_revenue_pct
    FROM revenue_analysis
)
SELECT
    customer_key,
    customer_revenue,
    total_revenue,
    ROUND(revenue_contribution_pct, 2) AS revenue_contribution_pct,
    cumulative_revenue,
    ROUND(cumulative_revenue_pct, 2) AS cumulative_revenue_pct
FROM final_cte
WHERE cumulative_revenue - customer_revenue < total_revenue * 0.80
ORDER BY customer_revenue DESC, customer_key;
