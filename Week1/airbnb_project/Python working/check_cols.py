import duckdb, sys
sys.stdout.reconfigure(encoding="utf-8")
con = duckdb.connect()
cols = con.execute("DESCRIBE SELECT * FROM read_csv_auto('working/cleaned_listings.csv', sample_size=-1)").fetchall()
print(len(cols), "columns")
for c in cols[-5:]:
    print(c[0], c[1])