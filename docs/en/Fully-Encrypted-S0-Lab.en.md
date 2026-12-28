# Fully-Encrypted – S0 Lab Finding and Next S1 Slice

**28 December 2026 · S0 BLOCKED (preflight performed) · no encryption acceptance**

[Deutsch](../de/Fully-Encrypted-S0-Labor.de.md) · [Roadmap](./Fully-Encrypted-Software-Roadmap.en.md) · [Backend decision](./Fully-Encrypted-Software-Backend.en.md)

## 1. Actual observations (S0-PRE-01)

| Check | Observed in the current execution environment |
| --- | --- |
| OS | Debian GNU/Linux 13 (trixie), 13.7; x86_64 |
| Kernel | 6.18.64 |
| Identity/rights | uid=1000 (agent); CapEff=0000000000000000, CapBnd=0000000000000000; sudo unavailable |
| Commands | cryptsetup, veracrypt, dmsetup and mkfs.ext4 not in PATH; dpkg-query does not find cryptsetup-bin/libcryptsetup12/e2fsprogs |
| Loop/mapper | losetup present; /dev/mapper/control, /dev/loop-control and /dev/loop0 absent |
| Mount tools | mount, umount, findmnt present; ext4 listed in /proc/filesystems |
| Conclusion | Tools, device nodes and privileges needed for real kernel mapping, filesystem creation and mounting are missing. Preflight cannot show encryption, correct unmount or restore. |

Performed only read-only environment checks (`cat /etc/os-release`, `uname`, `id`, `command -v`, `dpkg-query -W`, `ls`, `grep ^Cap /proc/self/status`, `/proc/filesystems`). No package installed, no elevated operation attempted, no image formatted, no mapping or mount created. No S0 functional test and no simulation. Actual backend version: unavailable. Debian web package version separately described in ADR-SW-001; not a substitute for installed-version checks.

| Test ID | Evidence | Status |
| --- | --- | --- |
| S0-PRE-01 | Environment/dependency check | performed; requirements not met |
| S0-LAB-01 | Create, format, map, mount, file I/O and close | blocked / not run |
| S0-LAB-02 | Reopen, wrong credential, no foreign state | blocked / not run |
| S0-LAB-03 | Unchanged read-only run | blocked / not run |
| S0-LAB-04 | Independently open closed copy | blocked / not run |
| S0-LAB-05 | Interrupt, busy mount, reject unknown data | blocked / not run |
| S0-INT-01 | Authenticated mode, data/metadata integrity | open; separate from S0 baseline |

## 2. Prerequisites for actual proof

Recommendation: small Debian 13 amd64 VM on SASD R&D KVM host (e.g. 2 vCPU/4 GB RAM, 16–20 GB virtual disk, at least 2 GiB actual free space; estimates, not binding hardware requirements). Disposable VM only, no physical drive passthrough, production mounts, shared host directories, USB passthrough or sensitive data. Snapshot before testing. Offline run after installing distribution packages `cryptsetup-bin`, `dmsetup`, `util-linux`, `mount`, `e2fsprogs`, `coreutils` (as VM administrator; `sudo` only if configured). Kernel loop/dm_crypt/ext4, valid device nodes, sufficient space and entropy. No broad permission changes or privileged container on production host. Disconnect VM network adapter before runs; no swap/hibernation/crashdump export or terminal capture. Record versions and VM snapshot ID.

**These instructions are an unexecuted manual lab procedure, not a script to paste blindly.** Read each command group separately, confirm expected identities and exit statuses; stop on any discrepancy. Never format `/dev/sd*`, `/dev/nvme*` or an existing mapper. On interruption do not clean globally; keep VM isolated and restore snapshot if ownership unclear. No real user credentials. No secrets, volume keys, `--dump-volume-key`, debug logs or shell tracing. Choose a distinct test-only passphrase and enter interactively without echo; not in commands/history/evidence.

## 3. Lab procedure (S0-LAB-01 through 05, not run)

### A. Preflight and private disposable image

As VM administrator after package install, check versions/rights. Stop if software/devices/kernel support unavailable.

```bash
# Record versions / Voraussetzungen protokollieren (no secrets).
cat /etc/os-release
uname -r
id
cryptsetup --version
losetup --version
mount --version
mkfs.ext4 -V
test -c /dev/mapper/control
test -c /dev/loop-control
```

Use same VM admin session for subsequent groups, a private directory, new file and unique mapping name. `findmnt`/ `cryptsetup status` must not report existing mount/mapper before creation (nonzero expected); inspect output and identity. Start new run if a collision occurs. `fallocate` reserves space on many filesystems, but thin-provisioned VM/host may still run out.

```bash
# In disposable VM only; run as VM administrator with tracing disabled.
set +x
umask 077
work=$(mktemp -d /var/tmp/fe-s0.XXXXXXXX) || exit 1
image="$work/lab.luks2"
mnt="$work/mnt"
name="fe-s0-${work##*.}"
mkdir -m 700 -- "$mnt" || exit 1
( set -o noclobber; : > "$image" ) || exit 1
fallocate -l 256M -- "$image" || exit 1
# Inspect file identity and available space before proceeding.
stat -c '%F %d:%i links=%h size=%s %n' -- "$image"
df -h -- "$work"
( test -f "$image" && test ! -L "$image" && test "$(stat -c %h -- "$image")" = 1 ) || exit 1
# Both commands below must report no existing association/mount.
losetup -j "$image"
findmnt --mountpoint "$mnt"
( test ! -e "/dev/mapper/$name" && test ! -L "/dev/mapper/$name" ) || exit 1
cryptsetup status "$name"
```


### B. Map and format only the verified loop

**S0 baseline intentionally lacks authentication:** ordinary AES-XTS baseline, Argon2id for test keyslot; no durable parameter decision. Check that block-device path returned by losetup belongs exactly to fresh owned file (major:minor and backing file, no foreign association), recheck before formatting. No `--batch-mode`. One slot, no tokens. Enter test passphrase twice at TTY. If failure do not reformat, determine actual state.

```bash
# Stop unless image is the fresh regular file and mapping name/mountpoint are free.
loop=$(losetup --find --show -- "$image") || exit 1
losetup --list --noheadings --output NAME,BACK-FILE,RO "$loop"
# Confirm exact backing file and that no other process/operation owns it.
test "$(losetup --list --noheadings --raw --output BACK-FILE "$loop")" = "$image" || exit 1
cryptsetup luksFormat --type luks2 --cipher aes-xts-plain64 --key-size 512 --pbkdf argon2id "$loop" || exit 1
# Confirm success, then inspect non-secret type/slots/parameters:
cryptsetup luksDump "$loop" || exit 1
cryptsetup open --type luks2 --tries 1 "$loop" "$name" || exit 1
cryptsetup status "$name"
lsblk -o NAME,TYPE,MAJ:MIN,RO,FSTYPE "$loop"
```

Successful open is not a filesystem. Check status, mapper/loop, LUKS2, expected UUID/KDF/cipher, no tokens, one active slot. Only then create ext4 on newly created mapper, mount and write synthetic data.

```bash
# Only after checking the exact newly acquired mapper -> loop -> image chain.
test "$(losetup --list --noheadings --raw --output BACK-FILE "$loop")" = "$image" || exit 1
test -b "/dev/mapper/$name" || exit 1
# Recheck mapper chain via cryptsetup status and lsblk immediately before mkfs.
mkfs.ext4 "/dev/mapper/$name" || exit 1
mount -t ext4 -o nodev,nosuid,noexec "/dev/mapper/$name" "$mnt" || exit 1
findmnt --mountpoint "$mnt" -o SOURCE,TARGET,FSTYPE,OPTIONS || exit 1
# Synthetic payload only / ausschließlich synthetische Testdaten.
printf '%s\n' 'Fully-Encrypted S0 synthetic fixture v1' > "$mnt/fixture.txt"
mkdir -- "$mnt/sub"
dd if=/dev/zero of="$mnt/sub/zeros.bin" bs=1024 count=64 status=none
(cd "$mnt" && sha256sum fixture.txt sub/zeros.bin) > "$work/expected.sha256"
sync
```

Verify file hashes, mount options, actual mapper. Leave directory, ensure no processes using mount. Close normally and verify all three layers independently. If unmount fails, leave mapping active; record failure and residual state. No force/lazy.

```bash
# Check actual source/identity before each cleanup; stop on first failure.
umount -- "$mnt" || exit 1
cryptsetup close "$name" || exit 1
# Verify mount absent and mapper inactive before detaching the exact owned loop.
findmnt --mountpoint "$mnt"
cryptsetup status "$name"
losetup -j "$image"
# Only if loop still exists AND the backing file is still the exact own image:
test "$(losetup --list --noheadings --raw --output BACK-FILE "$loop")" = "$image" || exit 1
losetup -d "$loop" || exit 1
# Verify no remaining association; autoclear can be delayed.
losetup -j "$image"
```

Skip detach if loop cleared automatically; do not touch ambiguous or foreign association. Closed only once own associations absent.

### C. Wrong credential, reopen and RO

On verified closed test image, acquire a new owned loop (as B, preferably RO). `cryptsetup open --type luks2 --readonly --tries 1 "$loop" "$name"` with wrong synthetic passphrase. Expected nonzero, no active mapper or mount; detach only owned loop after checking. Same image hash before/after. Then perform real RO run with correct secret. ext4 only after clean end B; RO alone insufficient due to journal replay. Dirty FS: no implicit repair or switching to RW.

```bash
sha256sum -- "$image" > "$work/closed-image.sha256"
loop=$(losetup --find --show --read-only -- "$image") || exit 1
losetup --list --noheadings --output NAME,BACK-FILE,RO "$loop"
cryptsetup open --type luks2 --readonly --tries 1 "$loop" "$name" || exit 1
cryptsetup status "$name"
lsblk -o NAME,TYPE,RO,FSTYPE "$loop"
mount -t ext4 -o ro,noload,nodev,nosuid,noexec "/dev/mapper/$name" "$mnt" || exit 1
findmnt --mountpoint "$mnt" -o SOURCE,TARGET,FSTYPE,OPTIONS || exit 1
(cd "$mnt" && sha256sum -c "$work/expected.sha256")
touch "$mnt/must-not-exist"
# Expected touch failure; close using the checked procedure above.
# Only after confirmed complete close:
sha256sum -c "$work/closed-image.sha256"
```

`touch` must fail, no such file afterwards. Apply checked close procedure B for RO. Full image hash exactly matches and all fixture file hashes correct. Hash is a lab comparison with known expectation, not format-level cryptographic authenticity.

### D. Independent full copy

Copy closed image on same reference system to a separate newly created file. Verify distinct inodes, no hardlinks. Not header-only. Open copy per C (own new mapping name/loop and new empty private mountpoint, same RO safeguards), compare payload hashes, cleanly close. Original remains closed; original and copy hashes remain unchanged afterward.

```bash
# Original closed, no mapper/loop/mount, no concurrent writers.
copy="$work/restore.luks2"
# Must not exist (including symlink); destination is inside our private directory.
( test ! -e "$copy" && test ! -L "$copy" ) || exit 1
cp --no-clobber --reflink=never -- "$image" "$copy" || exit 1
cmp -- "$image" "$copy" || exit 1
stat -c '%d:%i %h %n' -- "$image" "$copy"
# Use a NEW mapping name and mountpoint; in that separate run set image="$copy".
# Repeat RO and verified close (against original fixture manifest).
```


### E. Failure cases (separate runs on fresh disposable images)

- Busy mount: second VM shell keeps working directory inside owned mount. Normal unmount must fail and mapping remain; shell leaves cwd, then close normally.
- Interruption: stop after loop allocation, mapping and mount in individual runs; record actual owned resources and clean in reverse order only after positive identity checks. Interrupt backend operation using VM snapshot and new test file; no automatic repair. After SIGKILL/reboot re-observe state, do not trust shell variables.
- Reject new blank/truncated test copy on RO loop with explicit `--type luks2`; no format/repair, same hash. Assess copy with only one damaged redundant header region separately: automatic recovery possible and must be controlled for S1. Never modify original for tamper tests.
- Second open of same image is a separate S1 negative test; do not treat native tooling as assurance of application-wide uniqueness. No experimental concurrent RW mount of same filesystem.
- After each run use `findmnt`, `cryptsetup status` and `losetup -j` for exactly owned objects; leave original VM system volume untouched. After fully closed remove synthetic local test artifacts or reset VM. No `losetup -D`, global close/unmount or blind `rm -rf`.

Run S0-LAB-01–04 at least twice with fresh files, once after VM restart (original closed), offline. Record S0-LAB-05 and extend negative cases before S1 acceptance. Compare fixture hashes; never infer release from one successful command. S0-INT-01 separately per ADR-SW-001: qualify authenticated mode and test tamper, crash, RO, restore and rollback limits on separate copies.

## 4. Result record (fill for each run)

| Field | Content |
| --- | --- |
| Run ID, date, test ID | open |
| VM OS, kernel, cryptsetup, util-linux, ext4 tools, snapshot, offline evidence | open |
| Image path/identity/size, mapping name, loop/mapper major:minor, mount path | open |
| Format/cipher/KDF/slots/tokens, kernel options | open; no secrets/keys |
| Synthetic inputs, expected outcome | see test steps; never log secret |
| Actual result, exit codes | not run |
| Before/after hashes, state checks, observed errors | not run |
| Assessment, limits, remaining tasks | blocked until VM available |

## 5. Smallest S1 slice after S0 (not implemented)

**S1-A – create a new closed lab image.** Proposed normal entry point: `fully-encrypted create --lab --size-mib 256 ./example.luks2`. Mark TEST ONLY. Output path and verified state, never secrets. Command exclusively creates a regular file, prompts twice interactively, creates backend header and empty ext4 on owned mapping, verifies completion and fully closes; no persistent mount. No custom format; product mode remains undecided pending integrity gate. Start S1-A implementation only after S0-LAB-01..04 succeed and gate/scope resolved; lab output remains disposable. No password change, import, GUI, restore switch, device operations or backend plugin.

Components:
1. CLI/argument and size validation, FE-01 consent/loss warning, TTY or backend prompt and stable exit codes.
2. Create use case with exclusive creation, short identity/ownership transaction, state check before/after each operation.
3. Narrow cryptsetup adapter and separate OS adapter for loops/mappings/filesystem/mount status, fixed argv and privilege check, no shell string.
4. Test package: unit tests for input/path validation, argument lists/failure handling and state transitions; VM integration additionally real formatting, correct/wrong passphrase, no residual mappings. Interrupt before/after each step, collision, insufficient space, pre-existing file (hash unchanged), no tokens, TTY cancellation, synthetic secret sentinel (SW-01, SW-03, SW-04, SW-06, SW-08, SW-10). Not for production use.

Then **S1-B** open/status/close (including RO and busy mount), then **S1-C** closed backup/restore. Accept each on real platform; all SW-01..12 before release. No scaffolding for distant stages.

**Next concrete step:** prepare Debian 13 lab VM and run S0-LAB-01..04 there. Until then S0 blocked, S1-A planned. Strategy receives only ADR-SW-001 integrity finding, not new hardware requirements.
