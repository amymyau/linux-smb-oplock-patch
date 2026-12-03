#!/usr/bin/env bash
set -euo pipefail

FILE1="/mnt/smb1/oplock_test.bin"
FILE2="/mnt/smb2/oplock_test.bin"

python3 -c '
import time

f1 = open("'"$FILE1"'", "w+b")
f1.write(b"client1_data")
f1.flush()
print("[Client 1] Holding exclusive lease/oplock on /mnt/smb1...")
time.sleep(2)

f2 = open("'"$FILE2"'", "r+b")
print("[Client 2] Opened /mnt/smb2 - oplock/lease break triggered!")
f2.write(b"client2_override")
f2.flush()

f2.close()
f1.close()
print("[Done] Both file handles closed cleanly.")
