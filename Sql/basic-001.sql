USE amazon_forensics;

SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT NULLIF(TRIM(order_id), '')) AS distinct_order_ids,
    SUM(
        CASE
            WHEN TRIM(COALESCE(order_net_total, '')) IN ('', 'N/A', 'NULL', '-') THEN 0
            ELSE CAST(REPLACE(REPLACE(REPLACE(TRIM(order_net_total), ',', ''), '₹', ''), 'INR', '') AS DECIMAL(15,2))
        END
    ) AS raw_order_net_total_sum,
    SUM(
        CASE
            WHEN TRIM(COALESCE(payment_amount, '')) IN ('', 'N/A', 'NULL', '-') THEN 0
            ELSE CAST(REPLACE(REPLACE(REPLACE(TRIM(payment_amount), ',', ''), '₹', ''), 'INR', '') AS DECIMAL(15,2))
        END
    ) AS raw_payment_amount_sum
FROM amazon_business_orders_raw;