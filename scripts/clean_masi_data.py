# 📡 free trading signals — daily picks: https://194-242-56-10.sslip.io/m/gh
import pandas as pd
from pathlib import Path

# 1. تحديد مسارات الملفات
raw_path = Path("data/raw/masi_raw.csv")
processed_path = Path("data/processed/masi_clean.csv")

# 2. قراءة البيانات الخام
df = pd.read_csv(raw_path)

# 3. توحيد أسماء الأعمدة
df.columns = [col.strip().lower() for col in df.columns]
rename_map = {
    "date": "trade_date",
    "price": "close_price",
    "open": "open_price",
    "high": "high_price",
    "low": "low_price",
    "vol.": "volume",
    "volume": "volume",
    "change %": "change_pct"
}
df = df.rename(columns=rename_map)

# 4. تحويل التاريخ لصيغة YYYY-MM-DD القياسية لـ BigQuery
df["trade_date"] = pd.to_datetime(df["trade_date"], format="mixed").dt.strftime("%Y-%m-%d")

# 5. تنظيف أعمدة الأسعار من الفواصل وتحويلها لأرقام عشرية
price_cols = ["close_price", "open_price", "high_price", "low_price"]
for col in price_cols:
    if col in df.columns:
        df[col] = (
            df[col]
            .astype(str)
            .str.replace(",", "", regex=False)
            .str.strip()
        )
        df[col] = pd.to_numeric(df[col], errors="coerce")

# 6. تنظيف عمود حجم التداول (Volume)
def parse_volume(val):
    if pd.isna(val) or str(val).strip() in ["-", "", "nan"]:
        return 0.0
    val = str(val).replace(",", "").strip().upper()
    if val.endswith("K"):
        return float(val[:-1]) * 1_000
    if val.endswith("M"):
        return float(val[:-1]) * 1_000_000
    if val.endswith("B"):
        return float(val[:-1]) * 1_000_000_000
    return float(val)

if "volume" in df.columns:
    df["volume"] = df["volume"].apply(parse_volume)

# 7. ترتيب البيانات من الأقدم للأحدث وحذف التكرار والقيم الفارغة
df = df.dropna(subset=["trade_date", "close_price"])
df = df.drop_duplicates(subset=["trade_date"])
df = df.sort_values("trade_date", ascending=True).reset_index(drop=True)

keep_cols = [c for c in ["trade_date", "open_price", "high_price", "low_price", "close_price", "volume"] if c in df.columns]
df = df[keep_cols]

# 8. حفظ الملف المنظف
processed_path.parent.mkdir(parents=True, exist_ok=True)
df.to_csv(processed_path, index=False)

print(f"تم تنظيف البيانات بنجاح! عدد الأيام المسجلة: {len(df)}")
print(f"الفترة الزمنية: من {df['trade_date'].min()} إلى {df['trade_date'].max()}")
print(df.head())