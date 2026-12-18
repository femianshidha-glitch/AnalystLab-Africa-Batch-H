import duckdb, sys, os
sys.stdout.reconfigure(encoding="utf-8")
con = duckdb.connect()
print("File size MB:", round(os.path.getsize("raw/Reviews.csv")/1024/1024, 1))
con.sql("""
SELECT COUNT(*) AS review_rows,
       COUNT(DISTINCT listing_id) AS listings_with_reviews,
       MIN(date) AS first_date, MAX(date) AS last_date
FROM read_csv_auto('raw/Reviews.csv')
""").show()