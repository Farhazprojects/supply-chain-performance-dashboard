-- Step 4.1: On-time delivery by month
CREATE OR REPLACE VIEW mart.vw_on_time_monthly AS
SELECT d.year_month,
       count(*)                                    AS items_shipped,
       sum(1 - f.is_late)                          AS items_on_time,
       round(100.0 * avg(1 - f.is_late), 1)        AS on_time_pct
FROM dw.fact_order_item f
JOIN dw.dim_date d ON d.date_key = f.order_date_key
WHERE f.delivery_status <> 'Shipping canceled'
GROUP BY d.year_month;

-- Step 4.2: Late-delivery rate by region and shipping mode
CREATE OR REPLACE VIEW mart.vw_late_risk_region_mode AS
SELECT g.market,
       g.order_region,
       s.shipping_mode,
       s.sort_order,
       count(*)                                                 AS items_shipped,
       round(100.0 * avg(f.is_late), 1)                         AS late_pct,
       round(avg(f.days_ship_actual - f.days_ship_scheduled), 2) AS avg_days_over_schedule
FROM dw.fact_order_item f
JOIN dw.dim_geography g     USING (geography_key)
JOIN dw.dim_shipping_mode s USING (shipping_mode_key)
WHERE f.delivery_status <> 'Shipping canceled'
GROUP BY g.market, g.order_region, s.shipping_mode, s.sort_order;

-- Step 4.3: Sales and profit by month
CREATE OR REPLACE VIEW mart.vw_sales_profit_monthly AS
SELECT d.year_month,
       p.department_name,
       p.category_name,
       g.market,
       count(DISTINCT f.order_id)                                   AS orders,
       sum(f.quantity)                                              AS units,
       round(sum(f.sales), 2)                                       AS gross_sales,
       round(sum(f.item_total), 2)                                  AS net_sales,
       round(sum(f.profit), 2)                                      AS profit,
       round(100 * sum(f.profit) / nullif(sum(f.item_total), 0), 1) AS margin_pct
FROM dw.fact_order_item f
JOIN dw.dim_date d      ON d.date_key = f.order_date_key
JOIN dw.dim_product p   USING (product_key)
JOIN dw.dim_geography g USING (geography_key)
WHERE f.order_status NOT IN ('CANCELED', 'SUSPECTED_FRAUD')
GROUP BY d.year_month, p.department_name, p.category_name, g.market;

-- Step 4.4: Monthly demand per category
CREATE OR REPLACE VIEW mart.vw_category_demand_monthly AS
SELECT p.category_name,
       d.year_month,
       sum(f.quantity) AS units
FROM dw.fact_order_item f
JOIN dw.dim_date d    ON d.date_key = f.order_date_key
JOIN dw.dim_product p USING (product_key)
WHERE f.order_status NOT IN ('CANCELED', 'SUSPECTED_FRAUD')
GROUP BY p.category_name, d.year_month;
