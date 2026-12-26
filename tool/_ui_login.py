"""Tap/type login on Pixel via adb. Coords for 1080x2400 login layout."""
import subprocess
import time

ADB = r"C:\Users\uhnsp\AppData\Local\Android\Sdk\platform-tools\adb.exe"
EMAIL = "budget.pixel.20261217171915@gmail.com"
PASSWORD = "TestPass1234"


def adb(*args: str) -> None:
    subprocess.check_call([ADB, *args], stdout=subprocess.DEVNULL)


def tap(x: int, y: int) -> None:
    adb("shell", "input", "tap", str(x), str(y))
    time.sleep(0.5)


def type_text(text: str) -> None:
    escaped = text.replace(" ", "%s").replace("@", "\\@")
    subprocess.check_call([ADB, "shell", "input", "text", escaped])
    time.sleep(0.4)


def main() -> None:
    # Tuned from Pixel 8a Material login layout
    email_xy = (540, 520)
    password_xy = (540, 660)
    sign_in_xy = (540, 800)

    tap(*email_xy)
    type_text(EMAIL)

    tap(*password_xy)
    type_text(PASSWORD)

    adb("shell", "input", "keyevent", "KEYCODE_BACK")  # hide keyboard
    time.sleep(0.5)
    tap(*sign_in_xy)
    print("submitted sign-in")


if __name__ == "__main__":
    main()
