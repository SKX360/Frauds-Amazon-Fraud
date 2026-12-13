USE amazon_forensics;

DELETE FROM `po_anomalies`
WHERE `anomaly_id` = 20
  AND `anomaly_name` = 'Mirrored / Duplicated Cancelled Orders Sharing Identical Split Payment Figures';

INSERT INTO `po_anomalies` (
    `anomaly_id`,
    `anomaly_name`,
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
    20,
    'Mirrored / Duplicated Cancelled Orders Sharing Identical Split Payment Figures',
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
        TRIM(`order_date`) AS `clean_order_date`,
        UPPER(TRIM(`payment_instrument_type`)) AS `clean_payment_instrument_type`,
        COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`payment_amount`, '')) = ''
                  OR UPPER(TRIM(`payment_amount`)) IN ('N/A', 'NA', 'NULL', 'NONE')
                THEN NULL
                ELSE REPLACE(TRIM(`payment_amount`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) AS `clean_payment_amount`
    FROM amazon_business_orders_raw
    WHERE UPPER(TRIM(COALESCE(`order_status`, ''))) = 'CANCELLED'
      AND COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`order_net_total`, '')) = ''
                  OR UPPER(TRIM(`order_net_total`)) IN ('N/A', 'NA', 'NULL', 'NONE')
                THEN NULL
                ELSE REPLACE(TRIM(`order_net_total`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) = 0
      AND COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`payment_amount`, '')) = ''
                  OR UPPER(TRIM(`payment_amount`)) IN ('N/A', 'NA', 'NULL', 'NONE')
                THEN NULL
                ELSE REPLACE(TRIM(`payment_amount`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) > 0
      AND `payment_instrument_type` IS NOT NULL
      AND TRIM(`payment_instrument_type`) <> ''
      AND UPPER(TRIM(`payment_instrument_type`)) NOT IN ('N/A', 'NA', 'NULL', 'NONE')
    GROUP BY
        TRIM(`order_date`),
        UPPER(TRIM(`payment_instrument_type`)),
        COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`payment_amount`, '')) = ''
                  OR UPPER(TRIM(`payment_amount`)) IN ('N/A', 'NA', 'NULL', 'NONE')
                THEN NULL
                ELSE REPLACE(TRIM(`payment_amount`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
    HAVING COUNT(DISTINCT `order_id`) >= 2
) m
  ON TRIM(r.`order_date`) = m.`clean_order_date`
 AND UPPER(TRIM(r.`payment_instrument_type`)) = m.`clean_payment_instrument_type`
 AND COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(r.`payment_amount`, '')) = ''
                  OR UPPER(TRIM(r.`payment_amount`)) IN ('N/A', 'NA', 'NULL', 'NONE')
                THEN NULL
                ELSE REPLACE(TRIM(r.`payment_amount`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) = m.`clean_payment_amount`
WHERE UPPER(TRIM(COALESCE(r.`order_status`, ''))) = 'CANCELLED'
  AND COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(r.`order_net_total`, '')) = ''
                  OR UPPER(TRIM(r.`order_net_total`)) IN ('N/A', 'NA', 'NULL', 'NONE')
                THEN NULL
                ELSE REPLACE(TRIM(r.`order_net_total`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) = 0;
