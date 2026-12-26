"""Build a project-local JVM truststore that trusts Avast SSL scanning."""
from __future__ import annotations

import base64
import os
import shutil
import socket
import ssl
import subprocess
import tempfile
from pathlib import Path

HOST = "services.gradle.org"
JAVA_HOME = Path(os.environ.get("JAVA_HOME", r"C:\Users\uhnsp\.jdks\openjdk-25"))
SRC_CACERTS = JAVA_HOME / "lib" / "security" / "cacerts"
OUT_DIR = Path(__file__).resolve().parent / ".jvm_trust"
OUT_STORE = OUT_DIR / "cacerts"
STOREPASS = "changeit"


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    shutil.copy2(SRC_CACERTS, OUT_STORE)

    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    with socket.create_connection((HOST, 443), timeout=15) as sock:
        with ctx.wrap_socket(sock, server_hostname=HOST) as ssock:
            chain = list(ssock._sslobj.get_unverified_chain())

    print(f"chain={len(chain)} store={OUT_STORE}")
    for i, cert in enumerate(chain):
        der = cert.public_bytes(ssl.Encoding.DER)
        pem_path = OUT_DIR / f"chain_{i}.pem"
        b64 = base64.encodebytes(der).decode("ascii")
        pem_path.write_text(
            "-----BEGIN CERTIFICATE-----\n"
            + b64
            + "-----END CERTIFICATE-----\n",
            encoding="ascii",
        )
        info = subprocess.run(
            ["keytool", "-printcert", "-file", str(pem_path)],
            capture_output=True,
            text=True,
            check=False,
        )
        print("---", i, "---")
        print("\n".join((info.stdout or "").splitlines()[:4]))
        alias = f"avast-mitm-{i}"
        subprocess.run(
            [
                "keytool",
                "-delete",
                "-alias",
                alias,
                "-keystore",
                str(OUT_STORE),
                "-storepass",
                STOREPASS,
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        r = subprocess.run(
            [
                "keytool",
                "-importcert",
                "-noprompt",
                "-alias",
                alias,
                "-file",
                str(pem_path),
                "-keystore",
                str(OUT_STORE),
                "-storepass",
                STOREPASS,
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        print((r.stdout or r.stderr).strip())

    # Also try to pull Avast root from the Windows cert store if present.
    ps = r"""
$certs = @()
Get-ChildItem Cert:\LocalMachine\Root,Cert:\CurrentUser\Root,Cert:\LocalMachine\CA,Cert:\CurrentUser\CA -ErrorAction SilentlyContinue |
  Where-Object { $_.Subject -match 'Avast' } | ForEach-Object { $certs += $_ }
$i = 0
foreach ($c in $certs) {
  $path = Join-Path $env:TEMP ("avast_win_" + $i + ".cer")
  $bytes = $c.Export('Cert')
  [IO.File]::WriteAllBytes($path, $bytes)
  Write-Output $path
  $i++
}
"""
    r = subprocess.run(
        ["powershell", "-NoProfile", "-Command", ps],
        capture_output=True,
        text=True,
        check=False,
    )
    for line in (r.stdout or "").splitlines():
        path = line.strip()
        if not path or not Path(path).exists():
            continue
        alias = f"avast-win-{Path(path).stem}"
        subprocess.run(
            [
                "keytool",
                "-delete",
                "-alias",
                alias,
                "-keystore",
                str(OUT_STORE),
                "-storepass",
                STOREPASS,
            ],
            capture_output=True,
            check=False,
        )
        rr = subprocess.run(
            [
                "keytool",
                "-importcert",
                "-noprompt",
                "-alias",
                alias,
                "-file",
                path,
                "-keystore",
                str(OUT_STORE),
                "-storepass",
                STOREPASS,
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        print("win", alias, (rr.stdout or rr.stderr).strip())

    print("OK", OUT_STORE)


if __name__ == "__main__":
    main()
