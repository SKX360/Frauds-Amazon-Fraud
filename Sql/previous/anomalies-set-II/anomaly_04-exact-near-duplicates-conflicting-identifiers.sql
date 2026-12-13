USE amazon_forensics;

DELETE FROM anomalies WHERE `anomaly_index` = '04';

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
    '04' AS `anomaly_index`,
    'Exact and Near-Duplicate Rows & Conflicting Payment Identifiers' AS `anomaly_title`,
    r.`row_id`,
    r.`order_date`,
    r.`order_id`,
    r.`account_group`,
    r.`po_number`,
    r.`order_quantity`,
    r.`currency`,
    r.`order_subtotal`,
    r.`order_shipping_handling`,
    r.`order_gift_wrap`,
    r.`order_promotion`,
    r.`order_tax`,
    r.`order_net_total`,
    r.`order_status`,
    r.`order_receiving_status`,
    r.`order_received_quantity`,
    r.`account_user`,
    r.`account_user_email`,
    r.`payment_date`,
    r.`payment_amount`,
    r.`payment_instrument_type`,
    r.`payment_identifier`,
    r.`amazon_internal_product_category`,
    r.`asin`,
    r.`title`,
    r.`unspsc`,
    r.`segment`,
    r.`family`,
    r.`class`,
    r.`commodity`,
    r.`product_condition`,
    r.`listed_ppu`,
    r.`purchase_ppu`,
    r.`item_quantity`,
    r.`item_subtotal`,
    r.`item_shipping_handling`,
    r.`item_gift_wrap`,
    r.`item_promotion`,
    r.`item_shipping_tax`,
    r.`item_net_total`,
    r.`pricing_savings_program`,
    r.`pricing_discount_applied`,
    r.`hsn_code`,
    r.`receiving_status`,
    r.`received_quantity`,
    r.`received_date`,
    r.`receiver_name`,
    r.`receiver_email`,
    r.`gl_code`,
    r.`department`,
    r.`cost_center`,
    r.`project_code`,
    r.`location`,
    r.`custom_field`,
    r.`seller_name`
FROM amazon_business_orders_raw r
JOIN (
    SELECT
        TRIM(COALESCE(`order_id`, '')) AS `c_order_id`,
        TRIM(COALESCE(`order_date`, '')) AS `c_order_date`,
        TRIM(COALESCE(`asin`, '')) AS `c_asin`,
        TRIM(COALESCE(`title`, '')) AS `c_title`,
        COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`payment_amount`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        ) AS `c_pay`,
        COUNT(*) AS `row_cnt`,
        COUNT(DISTINCT UPPER(TRIM(COALESCE(`payment_instrument_type`, '')))) AS `inst_cnt`,
        COUNT(DISTINCT TRIM(COALESCE(`payment_identifier`, ''))) AS `id_cnt`
    FROM amazon_business_orders_raw
    WHERE TRIM(COALESCE(`order_id`, '')) NOT IN ('', 'N/A')
    GROUP BY
        TRIM(COALESCE(`order_id`, '')),
        TRIM(COALESCE(`order_date`, '')),
        TRIM(COALESCE(`asin`, '')),
        TRIM(COALESCE(`title`, '')),
        COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(`payment_amount`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        )
    HAVING COUNT(*) >= 2
        OR COUNT(DISTINCT UPPER(TRIM(COALESCE(`payment_instrument_type`, '')))) >= 2
        OR COUNT(DISTINCT TRIM(COALESCE(`payment_identifier`, ''))) >= 2
) dup
  ON TRIM(COALESCE(r.`order_id`, '')) = dup.`c_order_id`
 AND TRIM(COALESCE(r.`order_date`, '')) = dup.`c_order_date`
 AND TRIM(COALESCE(r.`asin`, '')) = dup.`c_asin`
 AND TRIM(COALESCE(r.`title`, '')) = dup.`c_title`
 AND COALESCE(
            CAST(
                NULLIF(
                    REGEXP_REPLACE(TRIM(COALESCE(r.`payment_amount`, '')), '[^0-9.-]', ''),
                    ''
                ) AS DECIMAL(18, 4)
            ),
            0
        ) = dup.`c_pay`;

SELECT
    `id`, `anomaly_index`, `anomaly_title`, `row_id`,
    `order_date`, `order_id`, `order_status`, `asin`, `payment_instrument_type`, `payment_identifier`, `payment_amount`, `title`
FROM anomalies
WHERE `anomaly_index` = '04'
ORDER BY `order_date`, `order_id`, `row_id`;
