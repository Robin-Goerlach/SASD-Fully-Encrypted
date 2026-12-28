#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# A fresh, non-production source/build directory is required. No sudo, flashing,
# secrets or persistent host changes are performed by this script.
set -euo pipefail

LAB="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST_TAG=4.11.0
MANIFEST_COMMIT=b95d496b47c6548e3e196adad75e78bde115a18c
PROBE_UUID=7d1de9b2-7c90-4e6d-935d-275ca29184b7
JOBS="${JOBS:-4}"

preflight() {
    local missing=0
    [[ "$(uname -m)" == x86_64 ]] || { echo "Expected x86_64 build host" >&2; return 1; }
    for cmd in git repo make gcc g++ curl python3 expect bison flex cpio rsync                ninja dtc openssl sha256sum xz bc cmake pkg-config; do
        if ! command -v "$cmd" >/dev/null; then
            echo "Missing prerequisite: $cmd" >&2
            missing=1
        fi
    done
    df -h .
    (( missing == 0 ))
}

if [[ "${1:-}" == --preflight && "$#" == 1 ]]; then
    preflight
    exit
fi
if [[ "$#" != 1 || -z "$1" || "$1" == -* ]]; then
    echo "Usage: bash run-qemu.sh --preflight | NEW_EMPTY_BUILD_DIRECTORY" >&2
    exit 2
fi
[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || { echo "Invalid JOBS" >&2; exit 2; }
preflight
mkdir -p -- "$1"
WORK="$(cd -- "$1" && pwd)"
if [[ -n "$(ls -A -- "$WORK")" ]] || [[ "$WORK" == "$LAB" || "$WORK" == "$LAB/"* ]]; then
    echo "Build directory must be empty and outside the lab source directory" >&2
    exit 2
fi
# The upstream Makefiles and QEMU argument construction expect ordinary paths.
for path in "$LAB" "$WORK"; do
    [[ "$path" =~ ^[a-zA-Z0-9_./-]+$ ]] || {
        echo "Use a build and repository path without spaces or shell metacharacters" >&2
        exit 2
    }
done
mkdir "$WORK/evidence" "$WORK/source"
EVIDENCE="$WORK/evidence"
finish() {
    local rc=$?
    for name in serial0.log serial1.log; do
        if [[ -f "$WORK/source/out/bin/$name" ]]; then
            cp -- "$WORK/source/out/bin/$name" "$EVIDENCE/" || true
        fi
    done
    printf "exit_code=%s\n" "$rc" > "$EVIDENCE/result.txt"
}
trap finish EXIT
cd "$WORK/source"
echo "H1.1: upstream OP-TEE $MANIFEST_TAG on QEMU virt; not NXP hardware"
repo init -u https://github.com/OP-TEE/manifest.git -b "$MANIFEST_TAG" -m qemu_v8.xml
actual_manifest="$(git -C .repo/manifests rev-parse HEAD)"
[[ "$actual_manifest" == "$MANIFEST_COMMIT" ]] || { echo "Manifest revision mismatch" >&2; exit 1; }
repo version | tee "$EVIDENCE/repo-version.txt"
repo sync -c -j "$JOBS"
repo manifest -r -o "$EVIDENCE/resolved-manifest.xml"
sha256sum "$EVIDENCE/resolved-manifest.xml" | tee "$EVIDENCE/manifest.sha256"

# The reviewed upstream 4.11.0 download recipe uses curl -k for GNU toolchains.
# Apply a narrow, auditable local hardening; never silently disable TLS checks.
python3 - <<'PY'
from pathlib import Path
p = Path("build/toolchain.mk")
text = p.read_text()
old = "curl --retry 5 -k -s -S -L"
new = "curl --fail --retry 5 --proto '=https' --proto-redir '=https' -s -S -L"
if text.count(old) != 1:
    raise SystemExit("Toolchain download recipe differs; review before proceeding")
p.write_text(text.replace(old, new))
PY
git -C build diff -- toolchain.mk | tee "$EVIDENCE/toolchain-download.patch"

# The upstream examples package discovers immediate subdirectories with
# CMakeLists.txt and ta/Makefile, building and installing both into the guest.
test ! -e optee_examples/sasd_red_box_h11
cp -R "$LAB/probe" optee_examples/sasd_red_box_h11
options=(RUST_ENABLE=n MEASURED_BOOT_FTPM=n COMPILE_NS_USER=64 COMPILE_S_USER=64
         SPMC_AT_EL=n XEN_BOOT=n PLAT_QEMU=virt QEMU_VIRTFS_ENABLE=n
         CFG_TEE_CORE_EMBED_INTERNAL_TESTS=y
         "QEMU_EXTRA_ARGS=-object rng-random,filename=/dev/urandom,id=rng0 -device virtio-rng-pci,rng=rng0,max-bytes=1024,period=1000 -nic none")
make -C build -j 2 aarch32-toolchain aarch64-toolchain "${options[@]}"
toolchains/aarch64/bin/aarch64-linux-gnu-gcc --version | tee "$EVIDENCE/aarch64-version.txt"
toolchains/aarch32/bin/arm-linux-gnueabihf-gcc --version | tee "$EVIDENCE/aarch32-version.txt"
sha256sum toolchains/*.tar.xz | tee "$EVIDENCE/toolchains.sha256"
make -C build -j "$JOBS" all "${options[@]}"

# Require actual outputs, not just a successful make exit.
ta="out-br/target/lib/optee_armtz/$PROBE_UUID.ta"
host="out-br/target/usr/bin/sasd_red_box_h11_probe"
sha256sum "$ta" "$host" out/bin/Image out/bin/bl1.bin out/bin/fip.bin \
    out-br/images/rootfs.cpio.gz | tee "$EVIDENCE/artifacts.sha256"
find out-br/build -type f -name "$PROBE_UUID.map" -print > "$EVIDENCE/linkmap-path.txt"
test -s "$EVIDENCE/linkmap-path.txt"
while IFS= read -r map; do sha256sum "$map"; done < "$EVIDENCE/linkmap-path.txt" |
    tee "$EVIDENCE/linkmaps.sha256"
make -C build -f Makefile -f "$LAB/qemu-probe.mk" sasd-h11-probe \
    "SASD_H11_EXPECT=$LAB/qemu-probe.exp" "${options[@]}"
cp out/bin/serial0.log out/bin/serial1.log "$EVIDENCE/"
# Require both worlds and all expected cases; a Linux-only success string is
# not enough to claim the TA executed.
for marker in 'SASD_H11_XTEST_RC=0' 'SASD_H11_PROBE_RC=0' \
              'H11 positive invocation: PASS' 'H11 invalid value: PASS' \
              'H11 invalid parameter types: PASS' 'H11 unknown command: PASS'; do
    grep -F "$marker" "$EVIDENCE/serial0.log"
done
grep -Eq 'regression_1001[[:space:]]+OK' "$EVIDENCE/serial0.log"
if grep -Fq 'skip test, pseudo TA not found' "$EVIDENCE/serial0.log"; then
    echo "Baseline pseudo TA missing; test skipped" >&2
    exit 1
fi
grep -F 'SASD-H11-PROBE: synthetic command executed' "$EVIDENCE/serial1.log"
echo "H1.1 virtual execution evidence: PASS"
