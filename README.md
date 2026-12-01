### Summary: Bare-Metal `ksmbd` `oplock.c` Validation Setup on Raspberry Pi CM4

* **Target Platform:** Raspberry Pi Compute Module 4 (`aarch64`, kernel `6.18.50+rpt-rpi-v8`)
* **Patch Scope:** `fs/smb/server/oplock.c` (`clear_and_wake_up_bit` atomic bit-clear and wait-queue wakeup cleanup)

#### Completed Steps
- **Kernel Tree & `vermagic` Alignment:** Cloned `rpi-6.18.y`, synced the booted kernel's `.config` and `Module.symvers`, and aligned `SUBLEVEL=50` and `EXTRAVERSION=+rpt-rpi-v8` (`6.18.50+rpt-rpi-v8 SMP preempt mod_unload modversions aarch64`).
- **On-Device Build & Module Insertion:** Enabled temporary `ccflags-y += -DDEBUG` in `fs/smb/server/Makefile`, compiled `ksmbd.ko` natively on the CM4, loaded dependencies (`libmd5`, `libarc4`, `nls_ucs2_utils`), and verified active module taint (`O`) alongside `ksmbd.mountd` listening on TCP port `445`.
- **Oplock Trace Instrumentation:** Enabled `[oplock]` subsystem logging in `/sys/class/ksmbd-control/debug` (`ksmbd.control -d oplock`) with live `dmesg -w` monitoring.

#### Next Steps
- [ ] Run concurrent multi-client SMB file opens/writes to trigger oplock and lease breaks across `fs/smb/server/oplock.c`.
- [ ] Verify clean wait-queue wakeups and lock teardown in `dmesg` and `/proc/locks`.
- [ ] Remove temporary `ccflags-y += -DDEBUG` from `fs/smb/server/Makefile` and generate the final upstream patch.


* ![oplock live debug](./docs/oplock_debug.png)











# Linux Kernel SMB Subsystem: Oplock Patch & Validation

Experimental patch for the in-kernel SMB server (`fs/smb/server/oplock.c`) focused on refining opportunistic lock handling and concurrency control.

## Overview
This repository documents an upstream Linux kernel contribution workflow, featuring cross-compilation toolchains, QEMU emulation scripts, and protocol-level testing setup.

## Project Structure
```text
├── patches/
│   └── smb-oplock-fix.patch      # Local patch generated via git diff
├── scripts/
│   └── build-emulate.sh          # Cross-compilation and QEMU run scripts
└── README.md

# linux-smb-oplock-patch
linux-smb-oplock-patch

Environment & Toolchain
Host: WSL2 / Bare-metal Raspberry Pi CM4

Target Architecture: aarch64

Cross-Compiler: aarch64-linux-gnu-gcc

Emulation Target: qemu-system-aarch64 (-M virt)

Build & Test Workflow
Cross-Compile Kernel:

Bash
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc)
Run in QEMU:

Bash
qemu-system-aarch64 -M virt -cpu cortex-a57 -smp 2 -m 1G \
    -kernel arch/arm64/boot/Image \
    -append "root=/dev/vda rw console=ttyAMA0" \
    -drive if=none,file=rootfs.ext4,id=hd0 -device virtio-blk-device,drive=hd0 \
    -netdev user,id=net0 -device virtio-net-device,netdev=net0 \
    -nographic
