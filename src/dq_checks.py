"""Run data-quality checks on staging and the star schema. Writes reports/dq_results.csv and .md."""
import os
from datetime import date

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()
engine = create_engine(os.environ["DATABASE_URL"])
results = []


def check(check_id, name, failed_rows, total_rows, severity="error"):
    if failed_rows == 0:
        status = "PASS"
    else:
        status = "WARN" if severity == "warn" else "FAIL"
    results.append({"id": check_id, "check": name, "failed_rows": int(failed_rows),
                    "total_rows": int(total_rows), "status": status})


def scalar(sql):
    with engine.connect() as conn:
        return conn.execute(text(sql)).scalar()


raw = pd.read_sql("SELECT * FROM staging.dataco_raw", engine)
n = len(raw)


def num(col):
    return pd.to_numeric(raw[col], errors="coerce")


# Uniqueness and completeness
check("C1", "order_item_id is unique", n - raw["order_item_id"].nunique(), n)
for col, nulls in raw.isna().sum().items():
    if nulls:
        check("C2", f"nulls in {col}", nulls, n, severity="warn")

# Validity
check("V1", "quantity above zero", (num("order_item_quantity") <= 0).sum(), n)
check("V2", "discount rate between 0 and 1", (~num("order_item_discount_rate").between(0, 1)).sum(), n)
check("V3", "unit price not negative", (num("order_item_product_price") < 0).sum(), n)
fmt = "%m/%d/%Y %H:%M"
order_dt = pd.to_datetime(raw["order_date_dateorders"], format=fmt, errors="coerce")
ship_dt = pd.to_datetime(raw["shipping_date_dateorders"], format=fmt, errors="coerce")
check("V4", "order date parses", order_dt.isna().sum(), n)
check("V5", "ship date not before order date", (ship_dt < order_dt).sum(), n)

# Consistency
calc_sales = num("order_item_product_price") * num("order_item_quantity")
check("K1", "sales = price x quantity", ((calc_sales - num("sales")).abs() > 0.01).sum(), n, "warn")
calc_total = num("sales") - num("order_item_discount")
check("K2", "item total = sales - discount", ((calc_total - num("order_item_total")).abs() > 0.01).sum(), n, "warn")
own_late = (num("days_for_shipping_real") > num("days_for_shipment_scheduled")).astype(int)
check("K3", "own late flag = Late_delivery_risk", (own_late != num("late_delivery_risk")).sum(), n, "warn")
check("K4", "profit per order = benefit per order",
      ((num("order_profit_per_order") - num("benefit_per_order")).abs() > 0.01).sum(), n, "warn")
check("K5", "customer_id = order_customer_id", (raw["customer_id"] != raw["order_customer_id"]).sum(), n, "warn")

# Warehouse integrity
fact_rows = scalar("SELECT count(*) FROM dw.fact_order_item")
check("W1", "fact rows = staging rows", abs(n - fact_rows), n)
keys = [("order_date_key", "dim_date", "date_key"),
        ("ship_date_key", "dim_date", "date_key"),
        ("customer_key", "dim_customer", "customer_key"),
        ("product_key", "dim_product", "product_key"),
        ("geography_key", "dim_geography", "geography_key"),
        ("shipping_mode_key", "dim_shipping_mode", "shipping_mode_key")]
for fk, dim, pk in keys:
    orphans = scalar(f"SELECT count(*) FROM dw.fact_order_item f "
                     f"LEFT JOIN dw.{dim} d ON f.{fk} = d.{pk} WHERE d.{pk} IS NULL")
    check("W2", f"no orphan {fk}", orphans, fact_rows)

out = pd.DataFrame(results)
out.to_csv("reports/dq_results.csv", index=False)
with open("reports/dq_results.md", "w") as f:
    f.write(f"# Data-quality results ({date.today()})\n\n")
    f.write(out.to_markdown(index=False))
print(out.to_string(index=False))
