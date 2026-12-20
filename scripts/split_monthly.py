"""
split_monthly.py
Split the Online Retail II Excel file into one CSV per month,
to simulate the monthly exports a real source system would produce.

Usage (from the project root, with .venv active):
    python scripts/split_monthly.py
"""
from pathlib import Path

import pandas as pd

# --- Paths, built from this script's location so it works from any folder ---
ROOT = Path(__file__).resolve().parent.parent
RAW_FILE = ROOT / "data" / "raw" / "online_retail_II.xlsx"
MONTHLY_DIR = ROOT / "data" / "monthly"
SAMPLE_DIR = ROOT / "data" / "sample"
SAMPLE_MONTH = "2010-01"   # month used for the small committed sample
SAMPLE_ROWS = 200


def main() -> None:
    # 1. Read BOTH sheets. sheet_name=None returns {sheet_name: DataFrame}.
    #    dtype=str keeps every value as text, like a raw export:
    #    no silent conversions of codes such as '85123A' or 'C536379'.
    print(f"Reading {RAW_FILE.name} (both sheets). This takes a few minutes...")
    sheets = pd.read_excel(RAW_FILE, sheet_name=None, dtype=str)
    for name, sheet in sheets.items():
        print(f"  sheet '{name}': {len(sheet):,} rows")

    df = pd.concat(sheets.values(), ignore_index=True)
    print(f"Total rows: {len(df):,}")

    # 2. Report exact duplicate rows, but don't remove them.
    #    Cleaning is the ingestion layer's job (Power Query), not this script's.
    dupes = df.duplicated().sum()
    print(f"Exact duplicate rows: {dupes:,} (kept on purpose)")

    # 3. Build a month key like '2010-01' from InvoiceDate.
    month = pd.to_datetime(df["InvoiceDate"]).dt.strftime("%Y-%m")

    # 4. Write one CSV per month.
    MONTHLY_DIR.mkdir(parents=True, exist_ok=True)
    for key, chunk in df.groupby(month, sort=True):
        out = MONTHLY_DIR / f"retail_{key}.csv"
        chunk.to_csv(out, index=False, encoding="utf-8")
        print(f"  wrote {out.name}: {len(chunk):,} rows")

    # 5. Save a small sample that is safe to commit to GitHub.
    SAMPLE_DIR.mkdir(parents=True, exist_ok=True)
    sample = df[month == SAMPLE_MONTH].head(SAMPLE_ROWS)
    sample_path = SAMPLE_DIR / f"retail_{SAMPLE_MONTH}_sample.csv"
    sample.to_csv(sample_path, index=False, encoding="utf-8")
    print(f"Sample saved: {sample_path.name} ({len(sample)} rows)")


if __name__ == "__main__":
    main()