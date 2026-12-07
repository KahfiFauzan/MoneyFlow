"""Verify apksigner's public certificate report against the expected key.

The APK signature itself must already have passed apksigner verify. Support
both Android SDK 37's V2 Signer: format and earlier Signer #1 reports.
Reject ambiguous, absent, or mismatched certificates; do not disable signing.
"""
import re
import sys
from pathlib import Path

HEX = re.compile(r"[0-9a-f]{64}")
CERT = re.compile(
    r"^\s*(?:Signer #\d+ certificate|V\d+(?:\.\d+)? Signer: certificate)"
    r" SHA-256 digest:\s*([0-9A-Fa-f:]+)\s*$",
    re.MULTILINE,
)
COUNT = re.compile(r"^\s*Number of signers:\s*(\d+)\s*$", re.MULTILINE)


def normalize(value):
    return value.replace(":", "").strip().lower()


def verify(report, expected):
    expected = normalize(expected)
    if not HEX.fullmatch(expected):
        raise ValueError("Invalid expected certificate fingerprint.")
    if COUNT.findall(report) != ["1"]:
        raise ValueError("Expected exactly one APK signer.")
    fingerprints = [normalize(value) for value in CERT.findall(report)]
    if not fingerprints or any(
        not HEX.fullmatch(value) or value != expected for value in fingerprints
    ):
        raise ValueError("Missing or mismatched APK certificate fingerprint.")
    return expected


def self_test():
    expected = "ab" * 32
    for label in (
        "Signer #1 certificate SHA-256 digest:",
        "V2 Signer: certificate SHA-256 digest:",
        "V3.1 Signer: certificate SHA-256 digest:",
    ):
        report = (
            "Verifies\nNumber of signers: 1\n"
            f"{label} {expected}\n"
            f"V2 Signer: public key SHA-256 digest: {'cd' * 32}\n"
        )
        assert verify(report, expected) == expected
    for report in (
        f"Number of signers: 2\nV2 Signer: certificate SHA-256 digest: {expected}\n",
        f"Number of signers: 1\nV2 Signer: public key SHA-256 digest: {expected}\n",
        f"Number of signers: 1\nV2 Signer: certificate SHA-256 digest: {'cd' * 32}\n",
        f"Number of signers: 1\nV2 Signer: certificate SHA-256 digest: {expected}\n"
        f"V3 Signer: certificate SHA-256 digest: {'cd' * 32}\n",
    ):
        try:
            verify(report, expected)
        except ValueError:
            continue
        raise AssertionError("Accepted an invalid certificate report.")
    print("APK certificate parser regression tests passed.")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
    elif len(sys.argv) == 3:
        try:
            print(verify(Path(sys.argv[1]).read_text(encoding="utf-8"), sys.argv[2]))
        except (ValueError, OSError) as error:
            sys.exit(str(error))
    else:
        sys.exit("Usage: verify-apk-certificate.py REPORT EXPECTED_SHA256")
