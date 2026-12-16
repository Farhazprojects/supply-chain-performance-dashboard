# Star schema design

Status: draft, written before the data was downloaded. Column names come from the published dataset description and must be checked against the real CSV in week 1.

## Grain

One row in the fact table is one order item (`Order Item Id`). An order with three products gives three fact rows that share one `Order Id`. This is the lowest level in the source file, so every KPI can be rolled up from it.

## Diagram

```
                  dim_date (order date)    dim_date (ship date)
                            \                  /
   dim_customer ---- fact_order_item ---- dim_product
                       /            \
          dim_geography              dim_shipping_mode
```

`dim_date` is used twice (a role-playing dimension). In Power BI the ship-date link is set as an inactive relationship and turned on with `USERELATIONSHIP` when needed.

## fact_order_item

| Column | Type | Source column | Notes |
|---|---|---|---|
| order_item_id | int, PK | Order Item Id | Degenerate key |
| order_id | int | Order Id | Degenerate key, used to count orders |
| order_date_key | int, FK | order date (DateOrders) | yyyymmdd |
| ship_date_key | int, FK | shipping date (DateOrders) | yyyymmdd |
| customer_key | int, FK | Customer Id | Lookup to dim_customer |
| product_key | int, FK | Product Card Id | Lookup to dim_product |
| geography_key | int, FK | Market, Order Region, Order Country, Order State, Order City | Lookup to dim_geography |
| shipping_mode_key | int, FK | Shipping Mode | Lookup to dim_shipping_mode |
| payment_type | text | Type | Low cardinality, kept on the fact |
| order_status | text | Order Status | Kept on the fact |
| delivery_status | text | Delivery Status | Kept on the fact |
| quantity | int | Order Item Quantity | |
| unit_price | numeric | Order Item Product Price | |
| discount_amount | numeric | Order Item Discount | |
| discount_rate | numeric | Order Item Discount Rate | |
| sales | numeric | Sales | Before discount |
| item_total | numeric | Order Item Total | After discount |
| profit | numeric | Order Profit Per Order | Name says per order, but it looks item-level. Checked in the data-quality step |
| days_ship_actual | int | Days for shipping (real) | |
| days_ship_scheduled | int | Days for shipment (scheduled) | |
| late_delivery_risk | smallint | Late_delivery_risk | 0/1 flag as supplied |
| is_late | smallint | derived | 1 when days_ship_actual > days_ship_scheduled, else 0. Stored as 0/1 because PostgreSQL exports booleans as t/f, which Power BI reads as text |

Payment type, order status and delivery status could go into a small junk dimension. They stay on the fact for now because it keeps the SQL and the Power BI model simpler. If the dashboard needs slicers on all three, they can be moved later.

## dim_date

| Column | Notes |
|---|---|
| date_key (PK) | yyyymmdd integer |
| full_date | date |
| year, quarter, month, month_name | |
| year_month | e.g. 2016-07, used on trend charts |
| week_of_year, day_of_week | |
| is_weekend | 0/1 flag |

Built with `generate_series` across the full order and ship date range, so there are no gaps on monthly charts.

## dim_product

| Column | Source |
|---|---|
| product_key (PK) | surrogate |
| product_card_id | Product Card Id |
| product_name | Product Name |
| list_price | Product Price |
| category_id, category_name | Category Id, Category Name |
| department_id, department_name | Department Id, Department Name |
| product_status | Product Status |

Category and department are flattened into the product table. A snowflake would save a little space, but Power BI works best with a flat star.

## dim_customer

| Column | Source |
|---|---|
| customer_key (PK) | surrogate |
| customer_id | Customer Id |
| customer_segment | Customer Segment |
| customer_city, customer_state, customer_country, customer_zipcode | Customer City, State, Country, Zipcode |

Names, email, password and street are left out on purpose. The email and password fields are reported to be masked in the source anyway, and the dashboard does not need personal details.

## dim_geography (order destination)

| Column | Source |
|---|---|
| geography_key (PK) | surrogate |
| market | Market |
| order_region | Order Region |
| order_country | Order Country |
| order_state | Order State |
| order_city | Order City |

This table describes where the order was shipped to. It is a different thing from the customer's home address in dim_customer. The late-delivery-by-region KPI uses this table. The `Latitude` and `Longitude` columns are not mapped yet, because it is unclear from the description whether they belong to the customer or the store. That gets checked in week 1.

## dim_shipping_mode

| Column | Notes |
|---|---|
| shipping_mode_key (PK) | surrogate |
| shipping_mode | Standard Class, Second Class, First Class, Same Day (to confirm) |

This is a fifth dimension that was not in the original brief. Shipping mode is one of the two main cuts for late-delivery risk, and a small table gives a clean slicer and a fixed sort order.

## KPI views (planned)

| View | What it returns |
|---|---|
| vw_on_time_monthly | On-time delivery % by month. Cancelled shipments are left out of the denominator |
| vw_late_risk_region_mode | Late-delivery rate by order region and shipping mode |
| vw_sales_profit_monthly | Sales, profit and margin by month, category and market |
| vw_category_demand_monthly | Quantity per category per month, used as the forecast input |

The exact on-time rule (actual days <= scheduled days, or the supplied `Delivery Status`) is decided after the data-quality checks show whether the two agree.
