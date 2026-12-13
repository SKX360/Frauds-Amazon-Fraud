USE amazon_forensics;

-- Clear prior Anomaly 04 rows so re-running stays idempotent
DELETE FROM anomalies WHERE `anomaly_index` = '04';

-- Insert matching rows for Anomaly 04: Exact and Near-Duplicate Rows & Conflicting Payment Identifiers
-- Uses MIN/MAX window functions instead of COUNT(DISTINCT ... OVER ()) for MySQL compatibility.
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
WITH raw_tagged AS (
    SELECT
        r.*,
        COUNT(*) OVER (
            PARTITION BY
                COALESCE(TRIM(`order_date`), ''),
                COALESCE(TRIM(`order_id`), ''),
                COALESCE(TRIM(`order_status`), ''),
                COALESCE(TRIM(`order_net_total`), ''),
                COALESCE(TRIM(`payment_date`), ''),
                COALESCE(TRIM(`payment_amount`), ''),
                COALESCE(TRIM(`payment_instrument_type`), ''),
                COALESCE(TRIM(`payment_identifier`), ''),
                COALESCE(TRIM(`asin`), ''),
                COALESCE(TRIM(`title`), ''),
                COALESCE(TRIM(`item_quantity`), ''),
                COALESCE(TRIM(`item_net_total`), '')
        ) AS exact_dup_cnt,
        MIN(NULLIF(TRIM(COALESCE(`payment_identifier`, '')), '')) OVER (
            PARTITION BY COALESCE(TRIM(`order_id`), ''), COALESCE(TRIM(`asin`), ''), COALESCE(TRIM(`order_date`), '')
        ) AS min_pay_id,
        MAX(NULLIF(TRIM(COALESCE(`payment_identifier`, '')), '')) OVER (
            PARTITION BY COALESCE(TRIM(`order_id`), ''), COALESCE(TRIM(`asin`), ''), COALESCE(TRIM(`order_date`), '')
        ) AS max_pay_id,
        MIN(NULLIF(TRIM(COALESCE(`payment_instrument_type`, '')), '')) OVER (
            PARTITION BY COALESCE(TRIM(`order_id`), ''), COALESCE(TRIM(`asin`), ''), COALESCE(TRIM(`order_date`), '')
        ) AS min_pay_inst,
        MAX(NULLIF(TRIM(COALESCE(`payment_instrument_type`, '')), '')) OVER (
            PARTITION BY COALESCE(TRIM(`order_id`), ''), COALESCE(TRIM(`asin`), ''), COALESCE(TRIM(`order_date`), '')
        ) AS max_pay_inst
    FROM amazon_business_orders_raw r
)
SELECT
    '04' AS `anomaly_index`,
    'Exact and Near-Duplicate Rows & Conflicting Payment Identifiers' AS `anomaly_title`,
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
FROM raw_tagged
WHERE exact_dup_cnt > 1
   OR (`min_pay_id` IS NOT NULL AND `max_pay_id` IS NOT NULL AND `min_pay_id` <> `max_pay_id`)
   OR (`min_pay_inst` IS NOT NULL AND `max_pay_inst` IS NOT NULL AND `min_pay_inst` <> `max_pay_inst`);

-- Review inserted Anomaly 04 evidence rows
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
    `asin`,
    `item_net_total`,
    `title`
FROM anomalies
WHERE `anomaly_index` = '04'
ORDER BY
    `order_date`,
    `order_id`,
    `row_id`;
