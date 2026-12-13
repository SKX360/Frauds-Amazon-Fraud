USE amazon_forensics;

DELETE FROM anomalies WHERE `anomaly_index` = '16';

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
    '16' AS `anomaly_index`,
    CASE
        WHEN COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`payment_amount`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        ) > COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`order_net_total`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        ) THEN 'Closed + Visa - Payment Exceeds Order Net Total'
        ELSE 'Closed + Visa - Unverified Authenticity'
    END AS `anomaly_title`,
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
WHERE UPPER(TRIM(COALESCE(`order_status`, ''))) = 'CLOSED'
  AND UPPER(TRIM(COALESCE(`payment_instrument_type`, ''))) = 'VISA'
  AND TRIM(COALESCE(`payment_identifier`, '')) NOT IN ('', 'N/A');

SELECT
    `id`,
    `anomaly_index`,
    `anomaly_title`,
    `row_id`,
    `order_date`,
    `order_id`,
    `order_status`,
    `payment_instrument_type`,
    `payment_identifier`,
    `order_net_total`,
    `payment_amount`,
    CASE
        WHEN COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`payment_amount`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        ) > COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`order_net_total`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        ) THEN COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`payment_amount`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        ) - COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`order_net_total`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        )
        ELSE 0
    END AS `excess_payment_amount`,
    `title`
FROM anomalies
WHERE `anomaly_index` = '16'
ORDER BY `anomaly_title`, `order_date`, `order_id`, `row_id`;
