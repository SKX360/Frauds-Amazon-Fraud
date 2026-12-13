USE amazon_forensics;

DELETE FROM `po_anomalies`
WHERE `anomaly_id` = 22
  AND `anomaly_name` = 'Components of a Row Not Adding Up to Net Total';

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
    22,
    'Components of a Row Not Adding Up to Net Total',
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
WHERE
    (
        COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`item_subtotal`, '')) = ''
                  OR UPPER(TRIM(`item_subtotal`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`item_subtotal`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
      + COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`item_shipping_handling`, '')) = ''
                  OR UPPER(TRIM(`item_shipping_handling`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`item_shipping_handling`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
      + COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`item_gift_wrap`, '')) = ''
                  OR UPPER(TRIM(`item_gift_wrap`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`item_gift_wrap`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
      + COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`item_promotion`, '')) = ''
                  OR UPPER(TRIM(`item_promotion`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`item_promotion`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
      + COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`item_shipping_tax`, '')) = ''
                  OR UPPER(TRIM(`item_shipping_tax`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`item_shipping_tax`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
    ) <> COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`item_net_total`, '')) = ''
                  OR UPPER(TRIM(`item_net_total`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`item_net_total`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
    OR (
        (
            `item_net_total` IS NULL
            OR TRIM(`item_net_total`) = ''
            OR UPPER(TRIM(`item_net_total`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
        )
        AND (
            COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`order_net_total`, '')) = ''
                  OR UPPER(TRIM(`order_net_total`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`order_net_total`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) <> 0
            OR COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`payment_amount`, '')) = ''
                  OR UPPER(TRIM(`payment_amount`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`payment_amount`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) <> 0
        )
    )
    OR (
        COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`item_net_total`, '')) = ''
                  OR UPPER(TRIM(`item_net_total`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`item_net_total`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      ) <> COALESCE(
        CAST(
            CASE
                WHEN TRIM(COALESCE(`order_net_total`, '')) = ''
                  OR UPPER(TRIM(`order_net_total`)) IN ('N/A', 'NA', 'NULL', 'NONE', '-')
                THEN NULL
                ELSE REPLACE(TRIM(`order_net_total`), ',', '')
            END AS DECIMAL(18, 2)
        ),
        0
      )
    );
