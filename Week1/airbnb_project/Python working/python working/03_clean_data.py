import duckdb, sys
sys.stdout.reconfigure(encoding="utf-8")
con = duckdb.connect()

con.execute("""
CREATE TABLE reviews_summary AS
SELECT listing_id, COUNT(*) AS review_count,
       MIN(date) AS first_review, MAX(date) AS last_review
FROM read_csv_auto('raw/Reviews.csv') GROUP BY listing_id
""")

con.execute("""
COPY (
  WITH p AS (
    SELECT city, quantile_cont(price, 0.995) AS p995
    FROM read_csv_auto('raw/Listings.csv', sample_size=-1)
    WHERE price > 0 GROUP BY city
  )
  SELECT l.*,
         COALESCE(r.review_count, 0) AS review_count,
         r.first_review, r.last_review,
         (l.price > p.p995) AS is_price_outlier
  FROM read_csv_auto('raw/Listings.csv', sample_size=-1) l
  JOIN p ON l.city = p.city
  LEFT JOIN reviews_summary r ON l.listing_id = r.listing_id
  WHERE l.price > 0
) TO 'working/cleaned_listings.csv' (HEADER, DELIMITER ',')
""")

print("Cleaned rows:", con.execute("SELECT COUNT(*) FROM read_csv_auto('working/cleaned_listings.csv')").fetchone()[0])