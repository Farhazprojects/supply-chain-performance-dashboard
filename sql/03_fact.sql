DROP TABLE IF EXISTS dw.fact_order_item;
CREATE TABLE dw.fact_order_item AS
SELECT
    r.order_item_id::int                                                                    AS order_item_id,
    r.order_id::int                                                                         AS order_id,
    to_char(to_timestamp(r.order_date_dateorders, 'MM/DD/YYYY HH24:MI'), 'YYYYMMDD')::int    AS order_date_key,
    to_char(to_timestamp(r.shipping_date_dateorders, 'MM/DD/YYYY HH24:MI'), 'YYYYMMDD')::int AS ship_date_key,
    c.customer_key,
    p.product_key,
    g.geography_key,
    s.shipping_mode_key,
    r.type                                AS payment_type,
    r.order_status,
    r.delivery_status,
    r.order_item_quantity::int            AS quantity,
    r.order_item_product_price::numeric   AS unit_price,
    r.order_item_discount::numeric        AS discount_amount,
    r.order_item_discount_rate::numeric   AS discount_rate,
    r.sales::numeric                      AS sales,
    r.order_item_total::numeric           AS item_total,
    r.order_profit_per_order::numeric     AS profit,
    r.days_for_shipping_real::int         AS days_ship_actual,
    r.days_for_shipment_scheduled::int    AS days_ship_scheduled,
    r.late_delivery_risk::smallint        AS late_delivery_risk,
    (r.days_for_shipping_real::int > r.days_for_shipment_scheduled::int)::int::smallint AS is_late
FROM staging.dataco_raw r
JOIN dw.dim_customer      c ON c.customer_id = r.customer_id::int
JOIN dw.dim_product       p ON p.product_card_id = r.product_card_id::int
JOIN dw.dim_shipping_mode s ON s.shipping_mode = r.shipping_mode
JOIN dw.dim_geography     g ON g.market        = coalesce(r.market, 'Unknown')
                           AND g.order_region  = coalesce(r.order_region, 'Unknown')
                           AND g.order_country = coalesce(r.order_country, 'Unknown')
                           AND g.order_state   = coalesce(r.order_state, 'Unknown')
                           AND g.order_city    = coalesce(r.order_city, 'Unknown');

ALTER TABLE dw.fact_order_item ADD PRIMARY KEY (order_item_id);
ALTER TABLE dw.fact_order_item
    ADD FOREIGN KEY (order_date_key)    REFERENCES dw.dim_date (date_key),
    ADD FOREIGN KEY (ship_date_key)     REFERENCES dw.dim_date (date_key),
    ADD FOREIGN KEY (customer_key)      REFERENCES dw.dim_customer (customer_key),
    ADD FOREIGN KEY (product_key)       REFERENCES dw.dim_product (product_key),
    ADD FOREIGN KEY (geography_key)     REFERENCES dw.dim_geography (geography_key),
    ADD FOREIGN KEY (shipping_mode_key) REFERENCES dw.dim_shipping_mode (shipping_mode_key);

CREATE INDEX ON dw.fact_order_item (order_date_key);
CREATE INDEX ON dw.fact_order_item (product_key);
CREATE INDEX ON dw.fact_order_item (geography_key);
