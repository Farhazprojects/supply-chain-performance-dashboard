-- Step 2.3: dim_date
DROP TABLE IF EXISTS dw.dim_date CASCADE;
CREATE TABLE dw.dim_date AS
WITH bounds AS (
    SELECT min(d)::date AS start_d, max(d)::date AS end_d
    FROM (
        SELECT to_timestamp(order_date_dateorders, 'MM/DD/YYYY HH24:MI') AS d FROM staging.dataco_raw
        UNION ALL
        SELECT to_timestamp(shipping_date_dateorders, 'MM/DD/YYYY HH24:MI') FROM staging.dataco_raw
    ) x
)
SELECT to_char(g, 'YYYYMMDD')::int               AS date_key,
       g::date                                   AS full_date,
       extract(year FROM g)::int                 AS year,
       extract(quarter FROM g)::int              AS quarter,
       extract(month FROM g)::int                AS month,
       to_char(g, 'Mon')                         AS month_name,
       to_char(g, 'YYYY-MM')                     AS year_month,
       extract(week FROM g)::int                 AS week_of_year,
       extract(isodow FROM g)::int               AS day_of_week,
       (extract(isodow FROM g) IN (6, 7))::int   AS is_weekend
FROM bounds, generate_series(start_d, end_d, interval '1 day') AS g;

ALTER TABLE dw.dim_date ADD PRIMARY KEY (date_key);

-- Step 2.4: dim_shipping_mode
DROP TABLE IF EXISTS dw.dim_shipping_mode CASCADE;
CREATE TABLE dw.dim_shipping_mode AS
SELECT row_number() OVER (ORDER BY sort_order)::int AS shipping_mode_key,
       shipping_mode,
       sort_order
FROM (
    SELECT DISTINCT shipping_mode,
           CASE shipping_mode
               WHEN 'Same Day'       THEN 1
               WHEN 'First Class'    THEN 2
               WHEN 'Second Class'   THEN 3
               WHEN 'Standard Class' THEN 4
               ELSE 9
           END AS sort_order
    FROM staging.dataco_raw
) s;

ALTER TABLE dw.dim_shipping_mode ADD PRIMARY KEY (shipping_mode_key);

-- Step 2.5: dim_product
DROP TABLE IF EXISTS dw.dim_product CASCADE;
CREATE TABLE dw.dim_product AS
SELECT row_number() OVER (ORDER BY p.product_card_id)::int AS product_key, p.*
FROM (
    SELECT DISTINCT ON (product_card_id::int)
           product_card_id::int    AS product_card_id,
           product_name,
           product_price::numeric  AS list_price,
           category_id::int        AS category_id,
           category_name,
           department_id::int      AS department_id,
           department_name,
           product_status::int     AS product_status
    FROM staging.dataco_raw
    ORDER BY product_card_id::int
) p;

ALTER TABLE dw.dim_product ADD PRIMARY KEY (product_key);
CREATE UNIQUE INDEX ON dw.dim_product (product_card_id);

-- Step 2.6: dim_customer (excludes PII: names, email, password, street)
DROP TABLE IF EXISTS dw.dim_customer CASCADE;
CREATE TABLE dw.dim_customer AS
SELECT row_number() OVER (ORDER BY c.customer_id)::int AS customer_key, c.*
FROM (
    SELECT DISTINCT ON (customer_id::int)
           customer_id::int AS customer_id,
           customer_segment,
           customer_city,
           customer_state,
           customer_country,
           customer_zipcode
    FROM staging.dataco_raw
    ORDER BY customer_id::int
) c;

ALTER TABLE dw.dim_customer ADD PRIMARY KEY (customer_key);
CREATE UNIQUE INDEX ON dw.dim_customer (customer_id);

-- Step 2.7: dim_geography
DROP TABLE IF EXISTS dw.dim_geography CASCADE;
CREATE TABLE dw.dim_geography AS
SELECT row_number() OVER (ORDER BY market, order_region, order_country, order_state, order_city)::int AS geography_key,
       g.*
FROM (
    SELECT DISTINCT
           coalesce(market, 'Unknown')        AS market,
           coalesce(order_region, 'Unknown')  AS order_region,
           coalesce(order_country, 'Unknown') AS order_country,
           coalesce(order_state, 'Unknown')   AS order_state,
           coalesce(order_city, 'Unknown')    AS order_city
    FROM staging.dataco_raw
) g;

ALTER TABLE dw.dim_geography ADD PRIMARY KEY (geography_key);
