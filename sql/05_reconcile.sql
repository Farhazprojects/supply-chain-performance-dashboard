SELECT (SELECT count(*) FROM staging.dataco_raw)   AS staging_rows,
       (SELECT count(*) FROM dw.fact_order_item)   AS fact_rows;

SELECT (SELECT round(sum(sales::numeric), 2) FROM staging.dataco_raw) AS staging_sales,
       (SELECT round(sum(sales), 2) FROM dw.fact_order_item)          AS fact_sales;

-- Find staging rows that did not reach the fact table
SELECT r.order_item_id
FROM staging.dataco_raw r
LEFT JOIN dw.fact_order_item f ON f.order_item_id = r.order_item_id::int
WHERE f.order_item_id IS NULL
LIMIT 20;
