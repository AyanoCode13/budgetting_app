"""Verify category/cadence fields open when tapping arrow and field body."""
from __future__ import annotations

import re
import subprocess
import time
from pathlib import Path

ADB = r"C:\Users\uhnsp\AppData\Local\Android\Sdk\platform-tools\adb.exe"
DEV = "adb-48221FDAP002AM-xEWCa3._adb-tls-connect._tcp"
OUT = Path("tool")
FAB_XY = (852, 1809)
EXPENSES_TAB = (360, 1998)
INCOME_TAB = (600, 1998)


def adb(*args: str, check: bool = True) -> str:
    r = subprocess.run([ADB, "-s", DEV, *args], text=True, capture_output=True, check=False)
    if check and r.returncode != 0:
        raise RuntimeError((r.stderr or r.stdout or "") + f" :: {args}")
    return (r.stdout or "") + (r.stderr or "")


def shot(name: str) -> None:
    adb("shell", "screencap", "-p", "/sdcard/s.png")
    adb("pull", "/sdcard/s.png", str(OUT / name))
    print("shot", name)


def dump() -> str:
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml", check=False)
    adb("pull", "/sdcard/ui.xml", str(OUT / "_ui.xml"), check=False)
    return (OUT / "_ui.xml").read_text(encoding="utf-8", errors="ignore")


def nodes(ui: str) -> list[dict]:
    out = []
    for m in re.finditer(r"<node [^>]*>", ui):
        n = m.group(0)

        def attr(k: str) -> str:
            mm = re.search(rf'{k}="([^"]*)"', n)
            return mm.group(1) if mm else ""

        b = attr("bounds")
        bm = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", b)
        if not bm:
            continue
        x1, y1, x2, y2 = map(int, bm.groups())
        text = attr("text").replace("&#10;", "\n")
        desc = attr("content-desc").replace("&#10;", "\n")
        out.append(
            {
                "text": text,
                "desc": desc,
                "label": (desc or text).strip(),
                "clickable": attr("clickable") == "true",
                "x1": x1,
                "y1": y1,
                "x2": x2,
                "y2": y2,
                "cx": (x1 + x2) // 2,
                "cy": (y1 + y2) // 2,
            }
        )
    return out


def find(ui: str, *needles: str) -> dict | None:
    for n in nodes(ui):
        blob = (n["text"] + " " + n["desc"]).lower()
        if all(s.lower() in blob for s in needles):
            return n
    return None


def tap(x: int, y: int, pause: float = 1.0) -> None:
    print(f"tap ({x},{y})")
    adb("shell", "input", "tap", str(x), str(y))
    time.sleep(pause)


def sheet_open(ui: str) -> bool:
    labels = " ".join(n["label"].lower() for n in nodes(ui))
    return "scrim" in labels or ("utilities" in labels and "dismiss" in labels) or (
        "salary" in labels and "dismiss" in labels
    ) or ("weekly" in labels and "yearly" in labels)


def bring_front() -> None:
    adb("shell", "am", "start", "-n", "com.budgeting.budgeting_app/.MainActivity", check=False)
    time.sleep(1.5)


def open_dialog(tab: tuple[int, int], prefix: str) -> str:
    bring_front()
    tap(*tab, 1.5)
    tap(*FAB_XY, 1.6)
    ui = dump()
    shot(f"{prefix}_dialog.png")
    return ui


def test_field_taps(ui: str, field_needles: tuple[str, ...], prefix: str) -> None:
    field = find(ui, *field_needles)
    if not field:
        raise RuntimeError(f"field not found: {field_needles}")
    print("field", field["label"], field["x1"], field["y1"], field["x2"], field["y2"])

    # 1) Tap center of value text
    tap(field["cx"], field["cy"], 1.4)
    ui = dump()
    shot(f"{prefix}_tap_center.png")
    assert sheet_open(ui), "center tap did not open sheet"
    print("OK center tap")
    # dismiss via back
    adb("shell", "input", "keyevent", "KEYCODE_BACK")
    time.sleep(0.8)

    ui = dump()
    field = find(ui, *field_needles) or field
    # 2) Tap right side where dropdown arrow lives
    arrow_x = field["x2"] - 40
    tap(arrow_x, field["cy"], 1.4)
    ui = dump()
    shot(f"{prefix}_tap_arrow.png")
    assert sheet_open(ui), "arrow tap did not open sheet"
    print("OK arrow tap")
    adb("shell", "input", "keyevent", "KEYCODE_BACK")
    time.sleep(0.8)

    # Cancel dialog
    ui = dump()
    cancel = find(ui, "cancel")
    if cancel:
        tap(cancel["cx"], cancel["cy"], 1.0)


def main() -> None:
    ui = open_dialog(EXPENSES_TAB, "p9_exp")
    test_field_taps(ui, ("category",), "p9_exp_cat")
    ui = dump()
    test_field_taps(ui, ("monthly",), "p9_exp_cad") if find(ui, "monthly") else test_field_taps(ui, ("cadence",), "p9_exp_cad")

    # reopen expense for cadence if dialog closed
    if not find(dump(), "add expense"):
        ui = open_dialog(EXPENSES_TAB, "p9_exp2")
        test_field_taps(ui, ("monthly",), "p9_exp_cad2")

    ui = open_dialog(INCOME_TAB, "p9_inc")
    test_field_taps(ui, ("income category",), "p9_inc_cat")
    ui = dump()
    if find(ui, "monthly") or find(ui, "weekly") or find(ui, "cadence"):
        needles = ("monthly",) if find(ui, "monthly") else (("weekly",) if find(ui, "weekly") else ("cadence",))
        test_field_taps(ui, needles, "p9_inc_cad")
    shot("p9_verify_done.png")
    print("ALL OK")


if __name__ == "__main__":
    main()
