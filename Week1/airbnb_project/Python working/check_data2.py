import duckdb

con = duckdb.connect()

print("=== Listings Columns ===")
con.execute("DESCRIBE SELECT * FROM read_csv_auto('raw/Listings.csv') LIMIT 1")
for row in con.fetchall():
    print(row[0])

print("\n=== City wise Listings ===")
con.execute("""
SELECT city, COUNT(*) AS total
FROM read_csv_auto('raw/Listings.csv')
GROUP BY city ORDER BY total DESC
""")
for row in con.fetchall():
    print(row)