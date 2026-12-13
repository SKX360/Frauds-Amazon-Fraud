USE amazon_forensics;

CREATE OR REPLACE VIEW `v_po_anomaly_01_masked_non_visa_identifiers` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 1;

CREATE OR REPLACE VIEW `v_po_anomaly_02_anomaly_02` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 2;

CREATE OR REPLACE VIEW `v_po_anomaly_03_anomaly_03` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 3;

CREATE OR REPLACE VIEW `v_po_anomaly_04_anomaly_04` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 4;

CREATE OR REPLACE VIEW `v_po_anomaly_05_anomaly_05` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 5;

CREATE OR REPLACE VIEW `v_po_anomaly_06_anomaly_06` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 6;

CREATE OR REPLACE VIEW `v_po_anomaly_07_anomaly_07` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 7;

CREATE OR REPLACE VIEW `v_po_anomaly_08_anomaly_08` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 8;

CREATE OR REPLACE VIEW `v_po_anomaly_09_delayed_payment` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 9;

CREATE OR REPLACE VIEW `v_po_anomaly_10_title_audit_dismissed` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 10;

CREATE OR REPLACE VIEW `v_po_anomaly_11_high_quantity` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 11;

CREATE OR REPLACE VIEW `v_po_anomaly_12_repeat_asins` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 12;

CREATE OR REPLACE VIEW `v_po_anomaly_13_anomaly_13` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 13;

CREATE OR REPLACE VIEW `v_po_anomaly_14_payment_exceeding_order_net_total` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 14;

CREATE OR REPLACE VIEW `v_po_anomaly_15_anomaly_15` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 15;

CREATE OR REPLACE VIEW `v_po_anomaly_16_orders_multiple_visa_identifiers` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 16;

CREATE OR REPLACE VIEW `v_po_anomaly_17_cancelled_orders_and_na_payment_columns` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 17;

CREATE OR REPLACE VIEW `v_po_anomaly_18_anomaly_18` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 18;

CREATE OR REPLACE VIEW `v_po_anomaly_19_anomaly_19` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 19;

CREATE OR REPLACE VIEW `v_po_anomaly_20_mirrored_cancelled_split_payments` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 20;

CREATE OR REPLACE VIEW `v_po_anomaly_21_order_vs_summed_item_net_total` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 21;

CREATE OR REPLACE VIEW `v_po_anomaly_22_row_components_vs_net_total` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 22;

CREATE OR REPLACE VIEW `v_po_anomaly_23_full_order_total_repeated_per_row_payment` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 23;

CREATE OR REPLACE VIEW `v_po_anomaly_24_missing_gst_invoices_unreflected_tax` AS
SELECT *
FROM po_anomalies
WHERE `anomaly_id` = 24;
