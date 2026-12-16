# Data dictionary: DataCoSupplyChainDataset.csv

Source: Constante, Silva and Pereira (2019), Mendeley Data, version 5, CC BY 4.0. Both files matched the SHA-256 hashes published by Mendeley.

The file has 180,519 rows and 53 columns. Each row is one order item. The encoding is ISO-8859-1 (Latin-1), so pandas needs `encoding="latin-1"`. Every count and range below comes from profiling the file on 27 October 2026.


## Columns

| Column | Meaning | Data type | Used in | Notes |
|---|---|---|---|---|
| Type | How the customer paid | text | fact_order_item.payment_type | 4 values: DEBIT 69,295, TRANSFER 49,883, PAYMENT 41,725, CASH 19,616 |
| Days for shipping (real) | Days it actually took to ship the item | integer | fact_order_item.days_ship_actual | 0 to 6. Equals ship date minus order date (in whole days) on every row |
| Days for shipment (scheduled) | Days the shipping mode promised | integer | fact_order_item.days_ship_scheduled | 0 to 4 |
| Benefit per order | Profit on the item | decimal | Dropped | Same value as Order Profit Per Order on every row |
| Sales per customer | Item total after discount | decimal | Dropped | Despite the name, it equals Order Item Total on every row |
| Delivery Status | Outcome of the delivery | text | fact_order_item.delivery_status | Late delivery 98,977, Advance shipping 41,592, Shipping on time 32,196, Shipping canceled 7,754 |
| Late_delivery_risk | 1 if the item arrived late, 0 if not | integer (0/1) | fact_order_item.late_delivery_risk | 1 on exactly the Late delivery rows. Differs from our own is_late flag on 4,423 rows. All of those are cancelled shipments where real days > scheduled days |
| Category Id | Product category code | integer | dim_product.category_id | 51 IDs but 50 names. "Electronics" has two IDs (13 and 37) |
| Category Name | Product category name | text | dim_product.category_name | 50 values, e.g. Cleats, Women's Apparel |
| Customer City | Customer's city | text | dim_customer.customer_city | 563 values. The description says this is the city where the purchase was made |
| Customer Country | Customer's country | text | dim_customer.customer_country | Only 2 values: "EE. UU." (Spanish for USA) 111,146 rows and Puerto Rico 69,373. Recode "EE. UU." to United States |
| Customer Email | Customer's email | text | Dropped | Masked. Every row is XXXXXXXXX |
| Customer Fname | Customer's first name | text | Dropped | Personal detail, not needed |
| Customer Id | Customer code | integer | dim_customer.customer_id | 20,652 customers. Each has one segment, one city and one latitude/longitude pair |
| Customer Lname | Customer's last name | text | Dropped | Personal detail. 8 nulls |
| Customer Password | Masked customer key | text | Dropped | Every row is XXXXXXXXX |
| Customer Segment | Type of customer | text | dim_customer.customer_segment | Consumer, Corporate, Home Office |
| Customer State | Customer's state | text | dim_customer.customer_state | 46 values. The description says this is the state of the store where the purchase was registered. 3 rows hold a zip code here (see Customer Zipcode) |
| Customer Street | Customer's street address | text | Dropped | Personal detail. The description calls it the store's street |
| Customer Zipcode | Customer's postcode | text | dim_customer.customer_zipcode | Read as a number by pandas, so leading zeros are lost (Puerto Rico 00725 shows as 725). Store as text and pad to 5 digits. 3 nulls, on rows where the city is "CA" and the state is a zip code, so the address fields have shifted one place |
| Department Id | Department code | integer | dim_product.department_id | 11 values |
| Department Name | Department name | text | dim_product.department_name | 11 values, e.g. Fitness, Apparel, Golf, Footwear |
| Latitude | Latitude of the store | decimal | Dropped for now | One pair per customer, so it follows the customer and not the order. 227 rows fall outside a rough US and Puerto Rico box, e.g. Bend, Oregon at longitude -12.13. These look like sign or digit errors |
| Longitude | Longitude of the store | decimal | Dropped for now | See Latitude |
| Market | Continent-level market the order is sent to | text | dim_geography.market | LATAM 51,594, Europe 50,252, Pacific Asia 41,260, USCA 25,799, Africa 11,614 |
| Order City | Destination city | text | dim_geography.order_city | 3,597 values |
| Order Country | Destination country | text | dim_geography.order_country | 164 values, written in Spanish (Alemania, Brasil, Afganistán). Power BI maps need English names, so add an English column via a lookup table |
| Order Customer Id | Customer code on the order | integer | Dropped | Same as Customer Id on every row |
| order date (DateOrders) | Date and time the order was placed | date-time | fact_order_item.order_date_key | Format M/D/YYYY H:MM, e.g. 1/31/2018 22:56. Range 1 Jan 2015 to 31 Jan 2018 |
| Order Id | Order code | integer | fact_order_item.order_id | 65,752 orders. One order can have several items |
| Order Item Cardprod Id | Product code read by RFID | integer | Dropped | Same as Product Card Id on every row |
| Order Item Discount | Discount amount on the item | decimal | fact_order_item.discount_amount | 0 to 500. On 10,026 rows it differs from rate × sales by more than 5 cents (up to about $10) |
| Order Item Discount Rate | Discount as a fraction | decimal | fact_order_item.discount_rate | 18 values from 0 to 0.25 |
| Order Item Id | Order item code | integer | fact_order_item.order_item_id (PK) | Unique on all 180,519 rows, so it works as the fact grain |
| Order Item Product Price | Unit price before discount | decimal | fact_order_item.unit_price | Same as Product Price on every row |
| Order Item Profit Ratio | Profit divided by item total | decimal | Dropped | -2.75 to 0.5. Matches profit / item total within 0.01 on every row, so it is recalculated as a measure instead |
| Order Item Quantity | Units of the product on the item | integer | fact_order_item.quantity | 1 to 5 |
| Sales | Sales value before discount | decimal | fact_order_item.sales | Equals price × quantity on every row |
| Order Item Total | Sales value after discount | decimal | fact_order_item.item_total | Equals sales minus discount within 1 cent on every row |
| Order Profit Per Order | Profit on the item | decimal | fact_order_item.profit | Item level, despite the name. -4,274.98 to 911.80. 33,784 rows are negative |
| Order Region | World region the order is sent to | text | dim_geography.order_region | 23 values |
| Order State | Destination state or province | text | dim_geography.order_state | 1,089 values, Spanish spellings (e.g. Rajastán) |
| Order Status | Status of the order | text | fact_order_item.order_status | 9 values. CANCELED 3,692 and SUSPECTED_FRAUD 4,062 are left out of sales |
| Order Zipcode | Destination postcode | text | Dropped | 155,679 nulls (86%) |
| Product Card Id | Product code | integer | dim_product.product_card_id | 118 products. Each has one name and one price |
| Product Category Id | Product category code | integer | Dropped | Same as Category Id on every row |
| Product Description | Product description | text | Dropped | Empty on every row |
| Product Image | Link to the product image | text | Dropped | Not needed for the dashboard |
| Product Name | Product name | text | dim_product.product_name | 4 names have extra spaces (e.g. "Smart watch "). Trim when loading |
| Product Price | List price of the product | decimal | dim_product.list_price | 9.99 to 1,999.99 |
| Product Status | 1 if out of stock, 0 if available | integer (0/1) | Dropped | 0 on every row |
| shipping date (DateOrders) | Date and time the item shipped | date-time | fact_order_item.ship_date_key | Range 3 Jan 2015 to 6 Feb 2018. Never earlier than the order date |
| Shipping Mode | Shipping service chosen | text | dim_shipping_mode.shipping_mode | Standard Class 107,752, Second Class 35,216, First Class 27,814, Same Day 9,737 |
