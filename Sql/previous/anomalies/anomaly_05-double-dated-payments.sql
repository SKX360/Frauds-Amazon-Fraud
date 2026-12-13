USE amazon_forensics;

-- Clear prior Anomaly 05 rows so re-running stays idempotent
DELETE FROM anomalies WHERE `anomaly_index` = '05';

-- Insert matching rows for Anomaly 05: Double-Dated Payment Entries on Single Orders
-- Targets Closed orders where the same Order ID appears with more than one distinct valid Payment Date.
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
WITH valid_payment_orders AS (
    SELECT
        TRIM(COALESCE(`order_id`, '')) AS norm_order_id
    FROM amazon_business_orders_raw
    WHERE TRIM(COALESCE(`order_id`, '')) <> ''
      AND TRIM(COALESCE(`order_status`, '')) = 'Closed'
      AND TRIM(COALESCE(`payment_date`, '')) <> ''
      AND UPPER(TRIM(COALESCE(`payment_date`, ''))) NOT IN ('N/A', 'NA', 'NULL', '-')
    GROUP BY TRIM(COALESCE(`order_id`, ''))
    HAVING MIN(TRIM(`payment_date`)) <> MAX(TRIM(`payment_date`))
)
SELECT
    '05' AS `anomaly_index`,
    'Double-Dated Payment Entries on Single Orders' AS `anomaly_title`,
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
INNER JOIN valid_payment_orders v
    ON TRIM(COALESCE(r.`order_id`, '')) = v.norm_order_id
WHERE TRIM(COALESCE(r.`order_status`, '')) = 'Closed';

-- Review inserted Anomaly 05 evidence rows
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
WHERE `anomaly_index` = '05'
ORDER BY
    `order_id`,
    `payment_date`,
    `row_id`;
