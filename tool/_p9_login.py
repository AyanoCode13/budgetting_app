"""Sign in on Pixel 9 Pro with manual credentials, then exercise category sheets."""
from __future__ import annotations

import subprocess
import time
from pathlib import Path

ADB = r"C:\Users\uhnsp\AppData\Local\Android\Sdk\platform-tools\adb.exe"
DEV = "adb-48221FDAP002AM-xEWCa3._adb-tls-connect._tcp"
EMAIL_ADB = "testaccount1%40gmail%2Ecom"  # percent-escape @ and .
PASSWORD = "test1234"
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


def tap(x: float, y: float, pause: float = 0.55) -> None:
    adb("shell", "input", "tap", str(int(x)), str(int(y)))
    time.sleep(pause)


def swipe(x1: int, y1: int, x2: int, y2: int, ms: int = 300) -> None:
    adb("shell", "input", "swipe", str(x1), str(y1), str(x2), str(y2), str(ms))
    time.sleep(0.4)


def back(pause: float = 0.45) -> None:
    adb("shell", "input", "keyevent", "KEYCODE_BACK")
    time.sleep(pause)


def shot(name: str) -> None:
    adb("shell", "screencap", "-p", "/sdcard/s.png")
    adb("pull", "/sdcard/s.png", str(OUT / name))
    print("shot", name)


def clear_field() -> None:
    adb("shell", "input", "keyevent", "KEYCODE_MOVE_END", check=False)
    time.sleep(0.05)
    for _ in range(40):
        adb("shell", "input", "keyevent", "KEYCODE_DEL", check=False)
    time.sleep(0.15)


def dump_ui() -> str:
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml", check=False)
    adb("pull", "/sdcard/ui.xml", str(OUT / "_ui.xml"), check=False)
    p = OUT / "_ui.xml"
    return p.read_text(encoding="utf-8", errors="ignore") if p.exists() else ""


def on_home(ui: str) -> bool:
    markers = ("Expenses", "Income", "Spend", "content-desc=\"Home\"", "This month")
    return any(m in ui for m in markers)


def on_login(ui: str) -> bool:
    return "Continue with Google" in ui or ("Sign in" in ui and "Email" in ui)


def sign_in(w: int, h: int) -> bool:
    cx = w * 0.5
    adb("shell", "am", "force-stop", "com.budgeting.budgeting_app")
    time.sleep(0.9)
    adb("shell", "am", "start", "-n", "com.budgeting.budgeting_app/.MainActivity")
    time.sleep(2.4)
    shot("p9_01_mode.png")

    ui = dump_ui()
    # If sign-up mode (Name field), switch to Sign in
    if "Name" in ui and "Create an account" in ui:
        print("on signup — tap Sign in link")
        tap(cx, h * 0.52, 1.0)

    # Email
    tap(cx, h * 0.27, 0.7)
    clear_field()
    adb("shell", "input", "text", EMAIL_ADB)
    time.sleep(0.5)
    shot("p9_02_email.png")

    # Password — hide keyboard first if needed, then tap field
    back(0.4)
    tap(cx, h * 0.35, 0.7)
    clear_field()
    adb("shell", "input", "text", PASSWORD)
    time.sleep(0.4)
    back(0.5)
    shot("p9_03_ready.png")

    # Sign in
    tap(cx, h * 0.43, 1.0)
    for i in range(10):
        time.sleep(1.5)
        shot(f"p9_04_after_signin_{i}.png")
        ui = dump_ui()
        if on_home(ui):
            print("signed in")
            return True
        if "Invalid" in ui or "incorrect" in ui.lower() or "error" in ui.lower():
            print("login error in UI")
            break
        # still spinning?
        if not on_login(ui):
            print("left login UI")
            return True
    return on_home(dump_ui())


def ensure_signed_in_or_signup(w: int, h: int) -> bool:
    if sign_in(w, h):
        return True
    print("sign-in failed — trying create account")
    cx = w * 0.5
    adb("shell", "am", "force-stop", "com.budgeting.budgeting_app")
    time.sleep(0.8)
    adb("shell", "am", "start", "-n", "com.budgeting.budgeting_app/.MainActivity")
    time.sleep(2.2)
    # Go to signup
    tap(cx, h * 0.50, 1.0)  # Sign up link
    shot("p9_05_signup.png")
    # Name
    tap(cx, h * 0.24, 0.6)
    clear_field()
    adb("shell", "input", "text", "TestAccount")
    time.sleep(0.3)
    # Email
    tap(cx, h * 0.32, 0.6)
    clear_field()
    adb("shell", "input", "text", EMAIL_ADB)
    time.sleep(0.3)
    # Password
    back(0.3)
    tap(cx, h * 0.40, 0.6)
    clear_field()
    adb("shell", "input", "text", PASSWORD)
    back(0.4)
    shot("p9_06_signup_ready.png")
    tap(cx, h * 0.48, 1.0)  # Create an account
    for i in range(12):
        time.sleep(1.5)
        shot(f"p9_07_after_signup_{i}.png")
        ui = dump_ui()
        if on_home(ui):
            print("signed up")
            return True
        if not on_login(ui) and "Create an account" not in ui:
            return True
    return on_home(dump_ui())


def exercise_pickers(w: int, h: int) -> None:
    cx = w * 0.5

    # Expenses
    tap(w * 0.375, h * 0.955, 1.8)
    shot("p9_10_expenses.png")
    tap(w * 0.90, h * 0.87, 1.8)
    shot("p9_11_expense_dialog.png")
    tap(cx, h * 0.30, 1.5)
    shot("p9_12_expense_cat_sheet.png")
    tap(cx, h * 0.42, 1.1)
    shot("p9_13_expense_cat1.png")
    tap(cx, h * 0.30, 1.4)
    swipe(int(cx), int(h * 0.62), int(cx), int(h * 0.38), 280)
    tap(cx, h * 0.52, 1.1)
    shot("p9_14_expense_cat2.png")
    # Cadence open/close
    tap(cx, h * 0.46, 1.4)
    shot("p9_15_expense_cadence_sheet.png")
    tap(cx, h * 0.48, 1.0)
    shot("p9_16_expense_cadence.png")
    # Cancel
    tap(w * 0.28, h * 0.62, 1.0)

    # Income
    tap(w * 0.625, h * 0.955, 1.8)
    shot("p9_20_income.png")
    tap(w * 0.90, h * 0.87, 1.8)
    shot("p9_21_income_dialog.png")
    tap(cx, h * 0.30, 1.5)
    shot("p9_22_income_cat_sheet.png")
    tap(cx, h * 0.45, 1.1)
    shot("p9_23_income_cat1.png")
    tap(cx, h * 0.30, 1.4)
    tap(cx, h * 0.55, 1.1)
    shot("p9_24_income_cat2.png")
    tap(w * 0.28, h * 0.62, 1.0)
    shot("p9_99_done.png")


def main() -> None:
    w, h = size()
    print(f"size={w}x{h}")
    ok = ensure_signed_in_or_signup(w, h)
    shot("p9_08_auth_result.png")
    if not ok:
        print("AUTH FAILED")
        return
    exercise_pickers(w, h)
    print("done")


if __name__ == "__main__":
    main()
