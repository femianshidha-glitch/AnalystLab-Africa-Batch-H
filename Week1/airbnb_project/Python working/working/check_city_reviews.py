import duckdb, sys
sys.stdout.reconfigure(encoding="utf-8")
con = duckdb.connect()
con.sql("""
SELECT l.city, COUNT(*) AS review_records
FROM read_csv_auto('raw/Reviews.csv') r
JOIN read_csv_auto('raw/Listings.csv', sample_size=-1) l ON r.listing_id = l.listing_id
GROUP BY l.city ORDER BY review_records DESC
""").show()