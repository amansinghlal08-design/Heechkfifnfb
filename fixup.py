#!/usr/bin/env python3
"""Repair 20 single-character transcription slips in upgrade-v4.patch.gz.b64.
Positional byte fixes + md5 assertion; exits non-zero if anything is off."""
import hashlib, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PATH = os.path.join(HERE, "upgrade-v4.patch.gz.b64")

FIXES = [(8815, 'k'), (15123, '/'), (15847, 'B'), (16966, 'f'), (18421, 'g'), (20420, 'A'), (21054, '8'), (21477, 'j'), (21695, 'D'), (26746, 'A'), (28372, 'P'), (28428, '5'), (28504, '8'), (29230, 'E'), (29920, 'A'), (30225, 'R'), (32285, '8'), (33088, 'I'), (33089, '/'), (33130, 'v')]

def main():
    data = bytearray(open(PATH, "rb").read())
    for pos, correct in FIXES:
        data[pos] = ord(correct)
    fixed = bytes(data)
    assert len(fixed) == 34874, f"unexpected length {len(fixed)}"
    digest = hashlib.md5(fixed).hexdigest()
    if digest != "20b918074f96df042c42faef18cc85fb":
        sys.exit(f"repair failed: md5 {digest} != expected 20b918074f96df042c42faef18cc85fb")
    open(PATH, "wb").write(fixed)
    print("upgrade-v4.patch.gz.b64 repaired OK (md5 verified)")

if __name__ == "__main__":
    main()
