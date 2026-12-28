import re
from pathlib import Path

t = Path("tool/_ui.xml").read_text(encoding="utf-8")
print("len", len(t))
print("clickable", t.count('clickable="true"'))
print("text attrs", t.count("text="))
# show all clickable nodes
for m in re.finditer(
    r'<node[^>]*clickable="true"[^>]*>',
    t,
):
    node = m.group(0)
    text = re.search(r'text="([^"]*)"', node)
    desc = re.search(r'content-desc="([^"]*)"', node)
    bounds = re.search(r'bounds="([^"]*)"', node)
    cls = re.search(r'class="([^"]*)"', node)
    print(
        "CLICK",
        (desc.group(1) if desc else ""),
        (text.group(1) if text else ""),
        (cls.group(1) if cls else ""),
        (bounds.group(1) if bounds else ""),
    )
# also any non-empty text
for m in re.finditer(r'text="([^"]+)"[^>]*bounds="([^"]+)"', t):
    print("TEXT", m.group(1), m.group(2))
