import json
from pathlib import Path

stmts = json.loads(Path("tool/_migrate_statements.json").read_text(encoding="utf-8"))
batch_dir = Path("tool/_migrate_batches")
batch_dir.mkdir(exist_ok=True)
size = 12
for i in range(0, len(stmts), size):
    batch = stmts[i : i + size]
    path = batch_dir / f"batch_{i // size:02d}.json"
    path.write_text(json.dumps(batch), encoding="utf-8")
    print(path.name, len(batch))
print("TOTAL", len(stmts))
