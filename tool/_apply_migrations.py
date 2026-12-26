import os
import sys
from pathlib import Path

import psycopg2

ROOT = Path(__file__).resolve().parents[1]
env_path = ROOT / "tool" / "local.env"
for line in env_path.read_text(encoding="utf-8").splitlines():
    line = line.strip()
    if not line or line.startswith("#") or "=" not in line:
        continue
    key, value = line.split("=", 1)
    key = key.strip()
    value = value.strip().strip("'").strip('"')
    os.environ.setdefault(key, value)

url = os.environ.get("DATABASE_URL")
if not url:
    print("ERROR: DATABASE_URL missing after loading local.env")
    sys.exit(1)
if not url.startswith(("postgres://", "postgresql://")):
    print("ERROR: DATABASE_URL does not look like a postgres URI")
    sys.exit(1)

migrations = sorted((ROOT / "db" / "migrations").glob("*.sql"))
print(f"Applying {len(migrations)} migrations...")
try:
    conn = psycopg2.connect(url)
except Exception as exc:
    # Never print the DSN/password if the driver echoes it.
    print(f"ERROR: could not connect ({type(exc).__name__})")
    sys.exit(1)
conn.autocommit = True
try:
    with conn.cursor() as cur:
        for path in migrations:
            sql = path.read_text(encoding="utf-8")
            print(f" -> {path.name}", flush=True)
            try:
                cur.execute(sql)
            except Exception as exc:
                print(f"FAIL {path.name}: {type(exc).__name__}: {exc}")
                sys.exit(2)
finally:
    conn.close()

needed = [
    "profiles",
    "categories",
    "expenses",
    "income_sources",
    "income_categories",
    "saving_goals",
    "spend_transactions",
    "saving_contributions",
    "bank_connections",
    "bank_accounts",
    "bank_transactions",
]
conn = psycopg2.connect(url)
try:
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT tablename FROM pg_tables
            WHERE schemaname = 'public'
              AND tablename = ANY(%s)
            ORDER BY 1
            """,
            (needed,),
        )
        tables = [row[0] for row in cur.fetchall()]
        print("tables:", ", ".join(tables))
        missing = [name for name in needed if name not in tables]
        if missing:
            print("MISSING:", ", ".join(missing))
            sys.exit(3)
finally:
    conn.close()

print("migrations ok")
print(
    "Next: Neon Console → Data API → Refresh schema cache "
    "(or set NEON_API_KEY/PROJECT_ID/BRANCH_ID and run refresh_neon_schema_cache.ps1)."
)
