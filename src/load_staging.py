"""Load the raw DataCo CSV into staging.dataco_raw. All columns are loaded as text."""
import os
import re

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()
engine = create_engine(os.environ["DATABASE_URL"])
CSV = "data/raw/DataCoSupplyChainDataset.csv"


def snake(name):
    return re.sub(r"[^0-9a-z]+", "_", name.strip().lower()).strip("_")


try:
    df = pd.read_csv(CSV, dtype=str, keep_default_na=False)
except UnicodeDecodeError:
    df = pd.read_csv(CSV, dtype=str, keep_default_na=False, encoding="latin-1")

df.columns = [snake(c) for c in df.columns]
df = df.replace({"": None})

with engine.begin() as conn:
    conn.execute(text("DROP TABLE IF EXISTS staging.dataco_raw CASCADE"))
df.to_sql("dataco_raw", engine, schema="staging", index=False, chunksize=1_000, method="multi")

print(f"Loaded {len(df):,} rows and {df.shape[1]} columns")
print("\n".join(df.columns))
