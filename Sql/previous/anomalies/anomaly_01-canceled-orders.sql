USE amazon_forensics;

-- Clear prior Anomaly 01 rows so re-running stays idempotent
DELETE FROM anomalies WHERE `anomaly_index` = '01';

-- Insert matching rows for Anomaly 01: Payments Recorded on Cancelled Orders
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
SELECT
    '01' AS `anomaly_index`,
    'Payments Recorded on Cancelled Orders' AS `anomaly_title`,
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
FROM amazon_business_orders_raw
WHERE TRIM(COALESCE(`order_status`, '')) = 'Cancelled'
  AND (CASE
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
    END) > 0;

-- Review inserted Anomaly 01 evidence rows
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
WHERE `anomaly_index` = '01'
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
    `order_id`,
    `row_id`;
