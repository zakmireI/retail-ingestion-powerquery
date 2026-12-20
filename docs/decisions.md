# Decisions log

## 2026-12-20: Keep raw data out of Git
- **Decision:** `data/raw/` and `data/monthly/` are in `.gitignore`; only small samples go in `data/sample/`.
- **Why:** The full dataset is ~45 MB and GitHub limits files to 100 MB. The source is public, so the README links to it instead.