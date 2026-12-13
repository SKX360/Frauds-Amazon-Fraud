USE amazon_forensics;

-- Clear prior Anomaly 06 rows so re-running stays idempotent
DELETE FROM anomalies WHERE `anomaly_index` = '06';

-- Insert matching rows for Anomaly 06: Multi-Row Split Payments & Repeated Payment Figures Across Items
-- Identifies multi-row orders (>= 2 rows) that repeat positive payment figures across rows or
-- exhibit divergence between order_net_total and summed item_net_total across lines.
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
WITH order_metrics AS (
    SELECT
        TRIM(COALESCE(`order_id`, '')) AS norm_order_id,
        COUNT(*) AS total_rows,
        MAX(CASE
        WHEN TRIM(COALESCE(`order_net_total`, '')) = ''
          OR UPPER(TRIM(`order_net_total`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(`order_net_total`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(`order_net_total`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) AS max_order_net_total,
        SUM(CASE
        WHEN TRIM(COALESCE(`item_net_total`, '')) = ''
          OR UPPER(TRIM(`item_net_total`)) IN ('N/A', 'NA', 'NULL', '-')
          OR TRIM(COALESCE(`item_net_total`, '')) REGEXP '^[^0-9.-]+$'
        THEN 0.00
        ELSE CAST(
            REGEXP_REPLACE(
                REPLACE(REPLACE(REPLACE(TRIM(`item_net_total`), ',', ''), '₹', ''), 'INR', ''),
                '[^0-9.-]',
                ''
            ) AS DECIMAL(15,2)
        )
    END) AS sum_item_net_total
    FROM amazon_business_orders_raw
    WHERE TRIM(COALESCE(`order_id`, '')) <> ''
    GROUP BY TRIM(COALESCE(`order_id`, ''))
    HAVING COUNT(*) >= 2
),
repeated_payment_orders AS (
    SELECT DISTINCT
        TRIM(COALESCE(a.`order_id`, '')) AS norm_order_id
    FROM amazon_business_orders_raw a
    INNER JOIN amazon_business_orders_raw b
        ON TRIM(COALESCE(a.`order_id`, '')) = TRIM(COALESCE(b.`order_id`, ''))
       AND a.`row_id` <> b.`row_id`
    WHERE TRIM(COALESCE(a.`order_id`, '')) <> ''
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
),
flagged_orders AS (
    SELECT om.norm_order_id
    FROM order_metrics om
    WHERE ABS(om.max_order_net_total - om.sum_item_net_total) > 0.01
    UNION
    SELECT rpo.norm_order_id
    FROM repeated_payment_orders rpo
)
SELECT
    '06' AS `anomaly_index`,
    'Multi-Row Split Payments & Repeated Payment Figures Across Items' AS `anomaly_title`,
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
INNER JOIN flagged_orders fo
    ON TRIM(COALESCE(r.`order_id`, '')) = fo.norm_order_id;

-- Review inserted Anomaly 06 evidence rows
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
WHERE `anomaly_index` = '06'
ORDER BY
    `order_id`,
    `row_id`;
