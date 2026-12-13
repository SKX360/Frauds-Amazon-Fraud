use amazon_forensics;
select sum(payment_amount) as payment, sum(order_net_total) from amazon_business_orders_raw;