USE amazon_forensics;

-- Clear prior Anomaly 07 rows so re-running stays idempotent
DELETE FROM anomalies WHERE `anomaly_index` = '07';

-- Insert matching rows for Anomaly 07: Pooled / Shared Lump-Sum Payments Across Multiple Order IDs
-- Identifies rows where the exact same positive payment_amount appears across multiple distinct
-- Order IDs, especially where order_net_total differs across those orders.
INSERT INTO anomalies (
    `anomaly_index`,
    `anomaly_title`,
    `row_id`,
    `order_date`,
    `order_id`,
    `account_group`,
    `po_number`,
    `order_quantity`,
    `currency`,
    `order_subtotal`,
    `order_shipping_handling`,
    `order_gift_wrap`,
    `order_promotion`,
    `order_tax`,
    `order_net_total`,
    `order_status`,
    `order_receiving_status`,
    `order_received_quantity`,
    `account_user`,
    `account_user_email`,
    `payment_date`,
    `payment_amount`,
    `payment_instrument_type`,
    `payment_identifier`,
    `amazon_internal_product_category`,
    `asin`,
    `title`,
    `unspsc`,
    `segment`,
    `family`,
    `class`,
    `commodity`,
    `product_condition`,
    `listed_ppu`,
    `purchase_ppu`,
    `item_quantity`,
    `item_subtotal`,
    `item_shipping_handling`,
    `item_gift_wrap`,
    `item_promotion`,
    `item_shipping_tax`,
    `item_net_total`,
    `pricing_savings_program`,
    `pricing_discount_applied`,
    `hsn_code`,
    `receiving_status`,
    `received_quantity`,
    `received_date`,
    `receiver_name`,
    `receiver_email`,
    `gl_code`,
    `department`,
    `cost_center`,
    `project_code`,
    `location`,
    `custom_field`,
    `seller_name`
)
WITH pooled_payments AS (
    SELECT DISTINCT
        (CASE
        WHEN TRIM(COALESCE(a.`payment_amount`, '')) = ''
          OR UPPER(TRIM(a.`payment_amount`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(a.`payment_amount`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(a.`payment_amount`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) AS pooled_payment_amount
    FROM amazon_business_orders_raw a
    INNER JOIN amazon_business_orders_raw b
        ON TRIM(COALESCE(a.`order_id`, '')) <> ''
       AND TRIM(COALESCE(b.`order_id`, '')) <> ''
       AND TRIM(COALESCE(a.`order_id`, '')) <> TRIM(COALESCE(b.`order_id`, ''))
       AND (CASE
        WHEN TRIM(COALESCE(a.`payment_amount`, '')) = ''
          OR UPPER(TRIM(a.`payment_amount`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(a.`payment_amount`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(a.`payment_amount`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) > 0
       AND (CASE
        WHEN TRIM(COALESCE(a.`payment_amount`, '')) = ''
          OR UPPER(TRIM(a.`payment_amount`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(a.`payment_amount`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(a.`payment_amount`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) = (CASE
        WHEN TRIM(COALESCE(b.`payment_amount`, '')) = ''
          OR UPPER(TRIM(b.`payment_amount`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(b.`payment_amount`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(b.`payment_amount`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END)
       AND ABS((CASE
        WHEN TRIM(COALESCE(a.`order_net_total`, '')) = ''
          OR UPPER(TRIM(a.`order_net_total`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(a.`order_net_total`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(a.`order_net_total`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) - (CASE
        WHEN TRIM(COALESCE(b.`order_net_total`, '')) = ''
          OR UPPER(TRIM(b.`order_net_total`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(b.`order_net_total`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(b.`order_net_total`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END)) > 0.01
)
SELECT
    '07' AS `anomaly_index`,
    'Pooled / Shared Lump-Sum Payments Across Multiple Order IDs' AS `anomaly_title`,
    r.`row_id`,
    `order_date`,
    `order_id`,
    `account_group`,
    `po_number`,
    `order_quantity`,
    `currency`,
    `order_subtotal`,
    `order_shipping_handling`,
    `order_gift_wrap`,
    `order_promotion`,
    `order_tax`,
    `order_net_total`,
    `order_status`,
    `order_receiving_status`,
    `order_received_quantity`,
    `account_user`,
    `account_user_email`,
    `payment_date`,
    `payment_amount`,
    `payment_instrument_type`,
    `payment_identifier`,
    `amazon_internal_product_category`,
    `asin`,
    `title`,
    `unspsc`,
    `segment`,
    `family`,
    `class`,
    `commodity`,
    `product_condition`,
    `listed_ppu`,
    `purchase_ppu`,
    `item_quantity`,
    `item_subtotal`,
    `item_shipping_handling`,
    `item_gift_wrap`,
    `item_promotion`,
    `item_shipping_tax`,
    `item_net_total`,
    `pricing_savings_program`,
    `pricing_discount_applied`,
    `hsn_code`,
    `receiving_status`,
    `received_quantity`,
    `received_date`,
    `receiver_name`,
    `receiver_email`,
    `gl_code`,
    `department`,
    `cost_center`,
    `project_code`,
    `location`,
    `custom_field`,
    `seller_name`
FROM amazon_business_orders_raw r
INNER JOIN pooled_payments pp
    ON (CASE
        WHEN TRIM(COALESCE(`payment_amount`, '')) = ''
          OR UPPER(TRIM(`payment_amount`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(`payment_amount`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(`payment_amount`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) = pp.pooled_payment_amount
WHERE TRIM(COALESCE(r.`order_id`, '')) <> '';

-- Review inserted Anomaly 07 evidence rows
SELECT
    `id`,
    `anomaly_index`,
    `anomaly_title`,
    `row_id`,
    `order_date`,
    `order_id`,
    `order_status`,
    `order_net_total`,
    `payment_date`,
    `payment_amount`,
    `payment_instrument_type`,
    `payment_identifier`,
    `item_net_total`,
    `title`
FROM anomalies
WHERE `anomaly_index` = '07'
ORDER BY
    (CASE
        WHEN TRIM(COALESCE(`payment_amount`, '')) = ''
          OR UPPER(TRIM(`payment_amount`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(`payment_amount`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(`payment_amount`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) DESC,
    `payment_date`,
    `order_id`,
    `row_id`;
