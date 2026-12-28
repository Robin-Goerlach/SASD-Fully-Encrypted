# Fully-Encrypted – ADR-SW-001: Volume Backend and Security Boundaries

**28 December 2026 · Provisional S0 decision, not a production format**

[Deutsch](../de/Fully-Encrypted-Software-Backend.de.md) · [Roadmap](./Fully-Encrypted-Software-Roadmap.en.md) · [S0 lab](./Fully-Encrypted-S0-Lab.en.md)

## 1. Decision and context

Debian 13 amd64 in a disposable VM, cryptsetup/LUKS2 with exactly one newly-created file and ext4 as the **S0 reference candidate**. Fits the SASD Debian infrastructure, established kernel interfaces, no custom driver. No Windows/macOS support claim. VeraCrypt is the second examined option; no third backend implementation, plugin architecture, custom format or cryptographic primitives.

The existing [reference study](./ENCRYPTION-SOFTWARE-REFERENCE.md) distinguishes integrity and confidentiality. The decisive conflict follows from [FE-02/FE-04](./Fully-Encrypted-Protection-Levels.en.md), [AR-01/AR-02](./Fully-Encrypted-Architecture.en.md), and [TM-05/TM-06](./Fully-Encrypted-Threat-Model.en.md). **S0 demonstrates system integration alone. Product format release and S1 for real data are blocked.** Requirements are not weakened. No actual installed cryptsetup or VeraCrypt version could be obtained because neither is present. Debian's web package index lists cryptsetup-bin 2:2.7.5-2 (B2); record actual installed version including security updates in the lab.

## 2. Two candidates (documentary findings, not practical evidence)

| Criterion | cryptsetup / LUKS2 (B1–B10) | VeraCrypt (B11–B16) |
| --- | --- | --- |
| Transparent volume | Linux dm-crypt/device mapper; file via loop, inner filesystem independent. `open` maps, `mount` exposes filesystem. | File volume and transparent mount via platform-specific drivers/mechanisms; Unix and Windows CLI differ. |
| Privileges | Regular-file/header reading can work with file permissions; formatting regular file depends on version/path/loop. Loop, mapper, mount, unmount and close generally need administrative rights on reference Linux (CAP_SYS_ADMIN plus device access). | Linux privileged volume/mount operations, potentially sudo/backend helpers; Windows requires appropriate driver/installation or driver loading privileges. Verify exact rights per version. |
| Secret transfer | Interactive non-echo TTY; for later integration dedicated pipe using `--key-file -` (exact bytes, including any newline), no argv/env/file. Formatting over pipe suppresses confirmation; only exclusively created file after own confirmation. | Interactive prompt or B12 `--stdin` with `--non-interactive`; first-line/locale semantics. Never `--password` or PIN in argv. Not practically tested. |
| Keys and format | Standard visible LUKS2 header, independent volume key, keyslots, KDF (Argon2id explicit candidate); multiple slots usually represent alternative unlock paths, not AND. Passphrase only, no tokens/extra slots for S0/S1. | Own volume format, data/header keys, password/KDF/PIM and keyfiles; not LUKS-compatible. No Red Box enforcement inference. |
| Integrity | Ordinary dm-crypt AES-XTS: no cryptographic payload authentication. LUKS2 metadata checksums/redundancy detect some damage, not general adversarial policy authentication. Authenticated modes using dm-integrity possible, explicitly experimental in B3/B4; qualify independently. | B14 disclaims payload integrity/authenticity; does not satisfy FE-02 either. |
| Read-only | Loop and mapper RO, FS RO as well. ext4 needs `ro,noload` and cleanly closed state; journal replay may otherwise write, or skipping recovery can expose inconsistent view. | RO mount available; verify filesystem and unchanged bytes on each target platform. |
| Backup | Copy complete closed image; header backup contains header/keyslots only, not payload. Older headers can expose same volume key using previous secret. | Closed image can be copied; own header/recovery functionality; older headers/copies remain sensitive. |
| Interoperability | LUKS2 format + dm-crypt + compatible KDF/cipher + filesystem required. Linux first; test Linux-to-Linux copy. No native Windows/macOS or third-party support promise. | B11 lists Windows, macOS, Linux and others; same volume format version and compatible inner FS needed. Candidate potential, not tested. TrueCrypt mode removed in newer versions per B16; no migration promise. |
| License | GPL-2.0-or-later default, verify individual components (including library) and distribution. Use separately installed CLI rather than bundling/linking; SASD MIT code stays separate. | Apache 2.0 and TrueCrypt License 3.0 per B15; mixed terms/branding/distribution rules complicate bundling. No source reuse. |
| Assessment | Preferred for S0: Debian package ecosystem, few dependencies, observable kernel state. | Reserve if real cross-platform file volumes become more important; does not resolve integrity gate. |

License finding is preliminary technical assessment, not legal clearance. Later binary distribution requires checking actual version licenses, notices, source obligations and changes. No third-party binaries in MIT repository. S0 uses packages installed separately.

## 3. S0/S1 threat model before application implementation

| Case / asset | Assumptions, mitigation and residual limit |
| --- | --- |
| Stolen closed image and backups (TM-01) | Attacker has complete copies, including older generations. Random backend volume key, password-based keyslot, memory-hard KDF and strong secret; offline guessing remains possible, UI rate limits do not protect against it. No credential recovery absent valid unlock path. |
| Modified data/metadata (TM-05) | Check unknown format/type/flags/tokens/additional slots/unexpected KDF or size parameters before release. Header checksums, filesystem checks and public test hashes are not payload authentication. Ordinary XTS is not product format. |
| Old valid state (TM-06) | No trusted external version anchor in offline file container. Valid older state may go undetected; authenticated sectors do not automatically prevent replay of a sector. Distinguish rollback from integrity; no claim. |
| Open volume / compromised host (TM-08) | Trust kernel, backend, RAM, input and plaintext processing. Root/malware/keylogger can access during unlock/session. This is outside the protection boundary. No swap, hibernation, dumps, indexers or plaintext exports for lab data; assess production limits independently. |
| File loss, space, interruption (TM-10) | Allocate complete test file where possible, check space, explicit observed state, verify separate closed copy, never recover by automatic formatting. Data loss possible if file is deleted/destroyed or secret forgotten. |
| Operational privileges/tampering (TM-11) | Privileged actions only after validation and authorization, no generic root shell/API. Absolute trusted executable paths, fixed argument lists, no shell interpolation. Test untrusted file/FS only in isolated VM. |

**S0 lab exception:** Disposable image and synthetic data only; intentionally incomplete protection is not a fulfilled product requirement. Ordinary LUKS2-AES-XTS baseline; no output marketed as a Fully-Encrypted format or promised upgrade path.

## 4. Integrity gate and strategy handoff

1. FE-02, FE-04 and AR-01 remain mandatory. Ordinary LUKS2 and VeraCrypt fail these requirements. A checksum stored in the same untrusted image would not resolve the problem.
2. Candidate within same backend: LUKS2 authenticated encryption/dm-integrity. B3/B4 label the feature experimental. Before recommendation evaluate concrete maintained version/kernel, supported authenticated mode, key/metadata binding, journal/crash, RO, recovery, space/latency cost and sector replay/transplantation. SW-12 requires reproducible tamper tests on copies. Returning I/O error for changed ciphertext sectors (B8) does not prove all project requirements.
3. If the candidate cannot be sufficiently qualified, pause S1 format decision and ask strategy: retain scope and separately evaluate another established approach **or** explicitly approve a new confidentiality-only early product tier. Recommendation: retain existing requirements; no production container until resolved. No custom crypto or hidden switch.
4. A later approved format choice records explicit format/backend/filesystem version and accepted parameter profiles. Reject unsupported files without writes/conversion. No in-place switch: create new file with new volume key, transfer data from independently authorized source, fully verify, retain old copy until success confirmed. Historical copies retain old unlock policy; comply with FE-05.

## 5. Architecture of the small S1 slice (draft)

- CLI: inputs, no-echo passphrase prompt and confirmation on create; no password option. Fixed commands, no arbitrary backend flags. FE-01 before create: passphrase-only, loss implications, test-status warning.
- Workflow: absent / closed / mapped / mounted / inconsistent; derive observed state from loop/mapper/mount identity, not merely exit codes. Single open per file identity. Format only a regular file exclusively created by the operation; never symlinks, foreign or physical devices. Protect paths from substitution/races (safe directories, file identity via open descriptors and recheck at privileged boundary). Abort if identity cannot be proved.
- Backend adapter: few LUKS2 operations; native tools via exec without shell, no custom header. Create only with new passphrase slot, no hardware/token unlock. Open only after checking known profile with no alternate slots/tokens; `--disable-external-tokens` does not replace checking internal tokens or foreign headers. LUKS2 may automatically recover redundant metadata; inspect with block-level RO before format validation, without metadata writes; do not RW-open damaged/ambiguous copies. Test whether backend reliably reports damage before automatic recovery; otherwise gate remains open.
- OS adapter: loop binding, mapper status, mount/unmount and ownership/permissions. No permanent root service. S0 explicitly in admin VM; S1 initially explicit admin operations but no user input as root commands. Unprivileged orchestration / narrow authorized helper only after security review; no generic setuid or sudoers permission. Mount `nodev,nosuid,noexec` for lab data, RO additionally `ro,noload` and RO block layers; no automount/fstab. On interruption close only proven owned resources in reverse order, no force/lazy.
- Language not permanently chosen: native CLI for lab first. Provisional Python 3 for small orchestrator (available in Debian, standard library, argv/FD/exit code handling; no pip); review secret/process lifecycle first. Python cannot reliably guarantee zeroization of all secret copies due to GC/copying; prefer backend-owned TTY or later narrowly reviewed IPC, no bespoke key management. C++ alternative only on demonstrated need. No WPF/GUI before platform evidence.

**Close semantics:** normal unmount first, then close mapping and detach loop/verify autoclear; report closed only when all are gone. On failure report mapped/mounted/inconsistent with next action; no removal of foreign resources. For backup also verify image is not active elsewhere; future app must hold cooperative lock plus system checks. Unknown state blocks backup.

## 6. Sources (28 Dec 2026)


- B1: [cryptsetup project](https://gitlab.com/cryptsetup/cryptsetup)
- B2: [Debian trixie cryptsetup-bin package](https://packages.debian.org/trixie/cryptsetup-bin)
- B3: [cryptsetup(8), Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup.8.en.html)
- B4: [luksFormat(8), Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup-luksFormat.8.en.html)
- B5: [open(8), Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup-open.8.en.html)
- B6: [header backup, Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup-luksHeaderBackup.8.en.html)
- B7: [LUKS2 format specification](https://gitlab.com/cryptsetup/LUKS2-docs)
- B8: [kernel dm-integrity](https://docs.kernel.org/admin-guide/device-mapper/dm-integrity.html)
- B9: [kernel ext4 mount options](https://www.kernel.org/doc/html/latest/admin-guide/ext4.html)
- B10: [cryptsetup licensing](https://gitlab.com/cryptsetup/cryptsetup/-/blob/main/README.licensing)
- B11: [VeraCrypt supported OSes](https://veracrypt.io/en/Supported%20Operating%20Systems.html)
- B12: [VeraCrypt Unix CLI](https://veracrypt.io/en/Command%20Line%20Usage%20for%20Unix.html)
- B13: [VeraCrypt volume format](https://veracrypt.io/en/VeraCrypt%20Volume%20Format%20Specification.html)
- B14: [VeraCrypt integrity limits](https://veracrypt.io/en/Authenticity%20and%20Integrity.html)
- B15: [VeraCrypt licensing](https://veracrypt.io/en/VeraCrypt%20License.html)
- B16: [VeraCrypt historical TrueCrypt compatibility](https://veracrypt.io/en/TrueCrypt%20Support.html)
- B17: [RFC 9106 – Argon2](https://www.rfc-editor.org/rfc/rfc9106.html)
