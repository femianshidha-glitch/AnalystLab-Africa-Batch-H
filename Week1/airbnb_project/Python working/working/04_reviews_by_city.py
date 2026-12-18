import duckdb, sys
sys.stdout.reconfigure(encoding="utf-8")
con = duckdb.connect()
con.execute("CREATE TABLE l AS SELECT listing_id, city, room_type FROM read_csv_auto('raw/Listings.csv', sample_size=-1)")
con.execute("""
COPY (
  SELECT DATE_TRUNC('month', r.date) AS month, l.city, l.room_type, COUNT(*) AS reviews
  FROM read_csv_auto('raw/Reviews.csv') r JOIN l ON r.listing_id = l.listing_id
  GROUP BY 1,2,3 ORDER BY 1,2,3
) TO 'working/reviews_monthly_city.csv' (HEADER, DELIMITER ',')
""")
print("saved")