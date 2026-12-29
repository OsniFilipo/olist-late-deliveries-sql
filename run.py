"""Baixa os dados, monta o banco, roda os testes e salva os resultados.
Downloads the data, builds the database, runs the tests and saves the results.

Conexão | Connection: DATABASE_URL (ex.: postgresql://postgres:SENHA@localhost:5432/olist)
"""
import csv
import os
import urllib.request
from pathlib import Path

import psycopg2

ROOT = Path(__file__).parent
DATA, SQL, RESULTS = ROOT / "data", ROOT / "sql", ROOT / "results"
SOURCE = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets/"
TABLES = ["orders", "order_items", "order_reviews", "customers", "sellers"]


def main():
    DATA.mkdir(exist_ok=True)
    RESULTS.mkdir(exist_ok=True)
    conn = psycopg2.connect(os.environ.get("DATABASE_URL", "dbname=olist"))
    cur = conn.cursor()

    def run(name):
        cur.execute((SQL / name).read_text(encoding="utf-8"))
        print("ok ", name)

    run("01_raw.sql")
    for table in TABLES:
        path = DATA / f"olist_{table}_dataset.csv"
        if not path.exists():
            print("baixando | downloading", path.name)
            urllib.request.urlretrieve(SOURCE + path.name, path)
        with open(path, encoding="utf-8") as f:
            cur.copy_expert(f"COPY raw.{table} FROM STDIN CSV HEADER", f)

    for name in ["02_staging.sql", "03_marts.sql", "04_tests.sql"]:
        run(name)
    conn.commit()

    for path in sorted(SQL.glob("*.sql"))[4:]:
        run(path.name)
        with open(RESULTS / f"{path.stem}.csv", "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow([c.name for c in cur.description])
            w.writerows(cur.fetchall())
    conn.close()


if __name__ == "__main__":
    main()
