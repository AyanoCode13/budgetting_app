"""Sign in via Google picker already open (or reopen), then exercise category sheets."""
from __future__ import annotations

import subprocess
import time
from pathlib import Path

ADB = r"C:\Users\uhnsp\AppData\Local\Android\Sdk\platform-tools\adb.exe"
DEV = "adb-48221FDAP002AM-xEWCa3._adb-tls-connect._tcp"
OUT = Path("tool")


def adb(*args: str, check: bool = True) -> str:
    r = subprocess.run([ADB, "-s", DEV, *args], text=True, capture_output=True, check=False)
    if check and r.returncode != 0:
        raise RuntimeError((r.stderr or r.stdout or "") + f" :: {args}")
    return (r.stdout or "") + (r.stderr or "")


def size() -> tuple[int, int]:
    s = adb("shell", "wm", "size").strip().split()[-1]
    w, h = map(int, s.split("x"))
    return w, h


def tap(x: float, y: float, pause: float = 0.6) -> None:
    adb("shell", "input", "tap", str(int(x)), str(int(y)))
    time.sleep(pause)


def swipe(x1: int, y1: int, x2: int, y2: int, ms: int = 300) -> None:
    adb("shell", "input", "swipe", str(x1), str(y1), str(x2), str(y2), str(ms))
    time.sleep(0.45)


def back(pause: float = 0.5) -> None:
    adb("shell", "input", "keyevent", "KEYCODE_BACK")
    time.sleep(pause)


def shot(name: str) -> None:
    adb("shell", "screencap", "-p", "/sdcard/s.png")
    adb("pull", "/sdcard/s.png", str(OUT / name))
    print("shot", name)


def dump_ui() -> str:
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml", check=False)
    adb("pull", "/sdcard/ui.xml", str(OUT / "_ui.xml"), check=False)
    p = OUT / "_ui.xml"
    return p.read_text(encoding="utf-8", errors="ignore") if p.exists() else ""


def main() -> None:
    w, h = size()
    cx = w * 0.5
    print(f"size={w}x{h}")
    shot("p9_before_oauth.png")
    ui = dump_ui()
    if "accounts.google.com" in ui or "Choose an account" in ui or "Neon Auth" in ui:
        print("on google picker")
        # First account roughly mid-upper list
        tap(cx, h * 0.38, 2.0)
        # Wait for consent / redirect
        for i in range(12):
            time.sleep(2)
            shot(f"p9_oauth_wait_{i}.png")
            ui = dump_ui()
            if "Sign in" in ui and "Continue with Google" in ui:
                print("back on login")
                break
            if "Home" in ui or "Expenses" in ui or "Income" in ui or "Spend" in ui:
                print("reached app shell")
                break
            # possible consent Continue
            if "Continue" in ui or "Allow" in ui:
                tap(cx, h * 0.82, 1.5)
    else:
        print("not on picker — force Google from login")
        adb("shell", "am", "force-stop", "com.budgeting.budgeting_app")
        time.sleep(0.8)
        adb("shell", "am", "start", "-n", "com.budgeting.budgeting_app/.MainActivity")
        time.sleep(2.2)
        shot("p9_login2.png")
        # Continue with Google
        tap(cx, h * 0.58, 2.5)
        shot("p9_google_launch.png")
        time.sleep(2)
        tap(cx, h * 0.38, 3.0)
        for i in range(10):
            time.sleep(2)
            shot(f"p9_oauth_wait_{i}.png")
            ui = dump_ui()
            if "Home" in ui or "Expenses" in ui or "content-desc=\"Expenses\"" in ui:
                break
            if "Continue" in ui:
                tap(cx, h * 0.82, 1.5)

    shot("p9_after_auth.png")
    ui = dump_ui()
    print("ui snippet:", ui[ui.find("Budget") : ui.find("Budget") + 400] if "Budget" in ui else ui[:500])

    # Bring app to front if still in browser
    adb("shell", "am", "start", "-n", "com.budgeting.budgeting_app/.MainActivity", check=False)
    time.sleep(2.5)
    shot("p9_app_front.png")

    # --- Expenses category picker ---
    tap(w * 0.375, h * 0.955, 1.8)
    shot("p9_expenses.png")
    tap(w * 0.90, h * 0.87, 1.8)
    shot("p9_expense_dialog.png")
    # Category field (top of dialog)
    tap(cx, h * 0.30, 1.5)
    shot("p9_expense_cat_sheet.png")
    tap(cx, h * 0.42, 1.1)
    shot("p9_expense_cat1.png")
    # Reopen and pick another
    tap(cx, h * 0.30, 1.4)
    swipe(int(cx), int(h * 0.62), int(cx), int(h * 0.38), 280)
    tap(cx, h * 0.52, 1.1)
    shot("p9_expense_cat2.png")
    # Cadence
    tap(cx, h * 0.46, 1.4)
    shot("p9_expense_cadence_sheet.png")
    tap(cx, h * 0.48, 1.0)
    shot("p9_expense_cadence.png")
    # Cancel dialog
    tap(w * 0.28, h * 0.62, 1.0)

    # --- Income category picker ---
    tap(w * 0.625, h * 0.955, 1.8)
    shot("p9_income.png")
    tap(w * 0.90, h * 0.87, 1.8)
    shot("p9_income_dialog.png")
    tap(cx, h * 0.30, 1.5)
    shot("p9_income_cat_sheet.png")
    tap(cx, h * 0.45, 1.1)
    shot("p9_income_cat1.png")
    tap(cx, h * 0.30, 1.4)
    tap(cx, h * 0.55, 1.1)
    shot("p9_income_cat2.png")
    tap(w * 0.28, h * 0.62, 1.0)
    shot("p9_done.png")
    print("done")


if __name__ == "__main__":
    main()
