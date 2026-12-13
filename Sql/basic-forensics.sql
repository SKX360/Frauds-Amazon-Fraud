USE amazon_forensics;

-- 1. Table row counts (raw staging vs. lineage and analysis if created)
SELECT COUNT(*) AS raw_total_rows
FROM amazon_business_orders_raw;

-- 2. Raw string-based totals from staging (strips commas/N/A/currency symbols if present)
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

-- 3. Breakdown by order_status and payment_instrument_type in raw table
SELECT
    COALESCE(NULLIF(TRIM(order_status), ''), '(Blank)') AS order_status,
    COALESCE(NULLIF(TRIM(payment_instrument_type), ''), '(Blank)') AS payment_instrument_type,
    COUNT(*) AS row_count,
    SUM(
        CASE
            WHEN TRIM(COALESCE(payment_amount, '')) IN ('', 'N/A', 'NULL', '-') THEN 0
            ELSE CAST(REPLACE(REPLACE(REPLACE(TRIM(payment_amount), ',', ''), '₹', ''), 'INR', '') AS DECIMAL(15,2))
        END
    ) AS raw_payment_sum
FROM amazon_business_orders_raw
GROUP BY
    COALESCE(NULLIF(TRIM(order_status), ''), '(Blank)'),
    COALESCE(NULLIF(TRIM(payment_instrument_type), ''), '(Blank)')
ORDER BY row_count DESC;