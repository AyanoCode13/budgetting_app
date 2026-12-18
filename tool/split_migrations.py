"""Split db/migrations/*.sql into JSON statements, respecting $$ quotes."""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "db" / "migrations"
OUT = Path(__file__).resolve().parent / "_migrate_statements.json"


def split_sql(text: str) -> list[str]:
    # Drop full-line -- comments.
    lines = []
    for line in text.splitlines(keepends=True):
        if re.match(r"^\s*--", line):
            continue
        lines.append(line)
    cleaned = "".join(lines)

    stmts: list[str] = []
    cur: list[str] = []
    i = 0
    n = len(cleaned)
    while i < n:
        if cleaned.startswith("$$", i):
            j = cleaned.find("$$", i + 2)
            if j < 0:
                cur.append(cleaned[i:])
                break
            cur.append(cleaned[i : j + 2])
            i = j + 2
            continue

        m = re.match(r"\$[A-Za-z0-9_]*\$", cleaned[i:])
        if m:
            tag = m.group(0)
            j = cleaned.find(tag, i + len(tag))
            if j < 0:
                cur.append(cleaned[i:])
                break
            cur.append(cleaned[i : j + len(tag)])
            i = j + len(tag)
            continue

        ch = cleaned[i]
        if ch == "'":
            j = i + 1
            while j < n:
                if cleaned[j] == "'":
                    if j + 1 < n and cleaned[j + 1] == "'":
                        j += 2
                        continue
                    j += 1
                    break
                j += 1
            cur.append(cleaned[i:j])
            i = j
            continue

        if ch == ";":
            sql = "".join(cur).strip()
            if sql:
                stmts.append(sql)
            cur = []
            i += 1
            continue

        cur.append(ch)
        i += 1

    sql = "".join(cur).strip()
    if sql:
        stmts.append(sql)
    return stmts


def main() -> None:
    stmts: list[str] = []
    for path in sorted(ROOT.glob("*.sql")):
        stmts.extend(split_sql(path.read_text(encoding="utf-8")))
    OUT.write_text(json.dumps(stmts), encoding="utf-8")
    print(f"wrote {len(stmts)} statements to {OUT}")
    fn = next((s for s in stmts if "auth.user_id" in s), "")
    print("auth.user_id intact:", "$$" in fn and fn.count("$$") >= 2)


if __name__ == "__main__":
    main()
