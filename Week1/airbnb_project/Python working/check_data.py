import duckdb
import os

con = duckdb.connect()

print("=== Files in raw ===")
for f in os.listdir("raw"):
    print(f)

print("=== Listings ===")
con.execute("SELECT COUNT(*) FROM read_csv_auto('raw/Listings.csv')")
print("Listings rows:", con.fetchone())

print("=== Reviews ===")
con.execute("SELECT COUNT(*) FROM read_csv_auto('raw/Reviews.csv')")
print("Reviews rows:", con.fetchone())