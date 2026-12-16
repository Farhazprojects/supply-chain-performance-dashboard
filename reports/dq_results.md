# Data-quality results (2026-11-13)

| id   | check                                |   failed_rows |   total_rows | status   |
|:-----|:-------------------------------------|--------------:|-------------:|:---------|
| C1   | order_item_id is unique              |             0 |       180519 | PASS     |
| C2   | nulls in customer_lname              |             8 |       180519 | WARN     |
| C2   | nulls in customer_zipcode            |             3 |       180519 | WARN     |
| C2   | nulls in order_zipcode               |        155679 |       180519 | WARN     |
| C2   | nulls in product_description         |        180519 |       180519 | WARN     |
| V1   | quantity above zero                  |             0 |       180519 | PASS     |
| V2   | discount rate between 0 and 1        |             0 |       180519 | PASS     |
| V3   | unit price not negative              |             0 |       180519 | PASS     |
| V4   | order date parses                    |             0 |       180519 | PASS     |
| V5   | ship date not before order date      |             0 |       180519 | PASS     |
| K1   | sales = price x quantity             |             0 |       180519 | PASS     |
| K2   | item total = sales - discount        |          1224 |       180519 | WARN     |
| K3   | own late flag = Late_delivery_risk   |          4423 |       180519 | WARN     |
| K4   | profit per order = benefit per order |             0 |       180519 | PASS     |
| K5   | customer_id = order_customer_id      |             0 |       180519 | PASS     |
| W1   | fact rows = staging rows             |             0 |       180519 | PASS     |
| W2   | no orphan order_date_key             |             0 |       180519 | PASS     |
| W2   | no orphan ship_date_key              |             0 |       180519 | PASS     |
| W2   | no orphan customer_key               |             0 |       180519 | PASS     |
| W2   | no orphan product_key                |             0 |       180519 | PASS     |
| W2   | no orphan geography_key              |             0 |       180519 | PASS     |
| W2   | no orphan shipping_mode_key          |             0 |       180519 | PASS     |