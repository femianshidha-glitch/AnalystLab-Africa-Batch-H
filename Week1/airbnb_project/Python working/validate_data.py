import duckdb
import sys
sys.stdout.reconfigure(encoding="utf-8")

con = duckdb.connect()

con.execute("CREATE TABLE listings AS SELECT * FROM read_csv_auto('raw/Listings.csv', sample_size=-1)")
con.execute("CREATE TABLE reviews AS SELECT * FROM read_csv_auto('raw/Reviews.csv')")

def q(title, sql):
    print("\n===", title, "===")
    con.sql(sql).show(max_rows=40)

q("listing_id unique?", "SELECT COUNT(*) AS total, COUNT(DISTINCT listing_id) AS uniq FROM listings")
q("Orphan reviews (expect 0)", "SELECT COUNT(*) AS orphans FROM reviews r LEFT JOIN listings l ON r.listing_id=l.listing_id WHERE l.listing_id IS NULL")
q("Duplicated review_id (expect 160)", "SELECT COUNT() AS dup_ids FROM (SELECT review_id FROM reviews GROUP BY review_id HAVING COUNT()>1)")
q("Duplicate listing+review pairs (expect 0)", "SELECT COUNT(*)-COUNT(DISTINCT (listing_id, review_id)) AS dup_pairs FROM reviews")
q("Listings with no reviews", "SELECT COUNT(*) AS no_reviews FROM listings WHERE listing_id NOT IN (SELECT DISTINCT listing_id FROM reviews)")
q("Why rows were removed", "SELECT SUM((price IS NULL)::INT) AS null_price, SUM((price<=0)::INT) AS zero_or_neg, SUM((price>=10000)::INT) AS price_10000_plus FROM listings")
q("Removed by 10,000 cutoff, per city", "SELECT city, COUNT(*) AS removed FROM listings WHERE price>=10000 GROUP BY city ORDER BY removed DESC")
q("Missing values", "SELECT column_name, null_percentage FROM (SUMMARIZE listings) ORDER BY null_percentage DESC")

con.execute("COPY (SELECT DATE_TRUNC('month', date) AS month, COUNT(*) AS reviews FROM reviews GROUP BY 1 ORDER BY 1) TO 'working/reviews_monthly.csv' (HEADER)")
print("\nSaved working/reviews_monthly.csv")