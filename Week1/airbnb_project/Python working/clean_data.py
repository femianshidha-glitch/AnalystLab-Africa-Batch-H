import duckdb

con = duckdb.connect()

print("Cleaning started...")

# 1. Reviews ne cherkku - oru listing nu ethra reviews
con.execute("""
CREATE TABLE reviews_summary AS
SELECT 
    listing_id,
    COUNT(*) AS review_count,
    MIN(date) AS first_review,
    MAX(date) AS last_review
FROM read_csv_auto('raw/Reviews.csv')
GROUP BY listing_id
""")
print("Reviews summary ready")

# 2. Listings clean cheythu Reviews um join cheythu save cheyyu
con.execute("""
COPY (
SELECT 
    l.*,
    COALESCE(r.review_count, 0) AS review_count,
    r.first_review,
    r.last_review
FROM read_csv_auto('raw/Listings.csv') l
LEFT JOIN reviews_summary r ON l.listing_id = r.listing_id
WHERE l.price > 0 AND l.price < 10000
) TO 'working/cleaned_listings.csv' (HEADER, DELIMITER ',')
""")
print("Saved: working/cleaned_listings.csv")

# 3. Check
con.execute("SELECT COUNT(*) FROM read_csv_auto('working/cleaned_listings.csv')")
print("Cleaned rows:", con.fetchone())