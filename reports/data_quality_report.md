# Data-Quality Report

## Scope
* **Source file:** `data/raw/DataCoSupplyChainDataset.csv` (loaded into `staging.dataco_raw` and modelled in `dw.fact_order_item`).
* **Volume:** 180,519 order-item records across 53 raw columns, covering order dates from 1 January 2015 to 31 January 2018.
* **Date checks executed:** 13 November 2026 via `src/dq_checks.py`.

## Results

| id | check | failed_rows | total_rows | status |
| :--- | :--- | ---: | ---: | :--- |
| C1 | order_item_id is unique | 0 | 180519 | PASS |
| C2 | nulls in customer_lname | 8 | 180519 | WARN |
| C2 | nulls in customer_zipcode | 3 | 180519 | WARN |
| C2 | nulls in order_zipcode | 155679 | 180519 | WARN |
| C2 | nulls in product_description | 180519 | 180519 | WARN |
| V1 | quantity above zero | 0 | 180519 | PASS |
| V2 | discount rate between 0 and 1 | 0 | 180519 | PASS |
| V3 | unit price not negative | 0 | 180519 | PASS |
| V4 | order date parses | 0 | 180519 | PASS |
| V5 | ship date not before order date | 0 | 180519 | PASS |
| K1 | sales = price x quantity | 0 | 180519 | PASS |
| K2 | item total = sales - discount | 1224 | 180519 | WARN |
| K3 | own late flag = Late_delivery_risk | 4423 | 180519 | WARN |
| K4 | profit per order = benefit per order | 0 | 180519 | PASS |
| K5 | customer_id = order_customer_id | 0 | 180519 | PASS |
| W1 | fact rows = staging rows | 0 | 180519 | PASS |
| W2 | no orphan order_date_key | 0 | 180519 | PASS |
| W2 | no orphan ship_date_key | 0 | 180519 | PASS |
| W2 | no orphan customer_key | 0 | 180519 | PASS |
| W2 | no orphan product_key | 0 | 180519 | PASS |
| W2 | no orphan geography_key | 0 | 180519 | PASS |
| W2 | no orphan shipping_mode_key | 0 | 180519 | PASS |

## Issues and Actions
* **Completely empty column (`product_description`, 180,519 nulls):** Dropped when building `dw.dim_product`.
* **Sparse destination postcode (`order_zipcode`, 155,679 nulls):** Populated only for US orders (86.2% missing). Excluded from `dw.dim_geography`, which models geography down to `order_city`.
* **Minor customer nulls (`customer_lname` 8 nulls, `customer_zipcode` 3 nulls):** `customer_lname` was excluded along with other personal fields. The 3 missing customer postcodes were retained as nulls in `dw.dim_customer` because joins use `customer_id`.
* **Net item total rounding (`K2`, 1,224 rows):** In 0.68% of rows, `order_item_total` differs from `sales - order_item_discount` by more than $0.01 due to source rounding. Kept `item_total` as recorded for net sales calculations.
* **Late flag mismatch on cancelled orders (`K3`, 4,423 rows):** Cross-tabulation showed 100% agreement between `is_late` and `late_delivery_risk` across all completed and active shipments (73,788 on time; 98,977 late). All 4,423 discrepancies occur where `delivery_status = 'Shipping canceled'`, where actual shipping days exceeded scheduled days (`is_late = 1`) but the source system reset `late_delivery_risk` to `0`.

## Decisions
* **On-time delivery rule:** Use `is_late` (`days_ship_actual > days_ship_scheduled`) and exclude `delivery_status = 'Shipping canceled'` from the denominator.
* **Revenue and profit filter:** Exclude orders where `order_status IN ('CANCELED', 'SUSPECTED_FRAUD')` from net sales, profit, and unit demand views.
* **Forecast window:** Restrict monthly category demand modelling to **January 2015 through September 2017** (`2015-01` to `2017-09`, 33 months). From October 2017 to January 2018, monthly volume drops by over 55% and catalogue coverage shrinks from 24 categories to 8–20, indicating a structural regime change or incomplete extract at the end of the file.
* **Dropped fields:** Removed all direct personal identifiers (`customer_fname`, `customer_lname`, `customer_email`, `customer_password`, `customer_street`), the empty `product_description`, and the non-analytical `product_image` URL.

## Open Questions
* **Customer vs order coordinates:** `latitude` and `longitude` align with `customer_city` rather than the international `order_city` destination. Because the dashboard maps delivery performance by destination country and region, raw coordinates were omitted from the warehouse model.
