# Fully-Encrypted – Software Roadmap and TrueCrypt 7.1a Comparison

**28 December 2026 · Development draft, S0 blocked, no product release**

[Deutsch](../de/Fully-Encrypted-Software-Roadmap.de.md) · [Backend decision](./Fully-Encrypted-Software-Backend.en.md) · [S0 lab finding and next slice](./Fully-Encrypted-S0-Lab.en.md)

## 1. Baseline and assignment

Baseline: `main` at `fa37ba7ff7f181869933199522da6629e7c83473` in the renamed [SASD-Fully-Encrypted](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted). At software-document commit time, adopt the intervening hardware roadmap baseline `7d65b0ad3e952ef40feb83701823b33c162f6c76`; no hardware files modified. MIT license, README files, drafts and concept image only; no application, tests, workflows, or repository-local AGENTS.md. Main is the default branch; no open PRs or other branches at baseline review. Governing documents: [software initialization (German)](../de/Fully-Encrypted-Initialisierungsprompt-Software.de.md), [protection levels](./Fully-Encrypted-Protection-Levels.en.md), [threat model](./Fully-Encrypted-Threat-Model.en.md), [architecture](./Fully-Encrypted-Architecture.en.md), and [responsibilities](./Fully-Encrypted-Chat-Responsibilities.en.md).

Goal: independent offline software. First evidenced task: create a new password/passphrase file container, expose ordinary files as a volume, close it cleanly, back up as encrypted bytes, and restore an independent copy. No account, network, token, biometrics, or physical drives. Synthetic data only until product acceptance; no copied UI, TrueCrypt source, or historical executables. The historical 7.1a manual is a functional reference, not a format specification for our software.

## 2. Stages and gates

| Stage | Scope | Acceptance / gate | Status |
| --- | --- | --- | --- |
| S0 – Feasibility | Linux VM, established backend candidate, disposable file, ext4; technical comparison only | Actual creation, mapping, mount, write/read fixtures, clean close and reopen; wrong secret, RO and copy as additional checks. Record versions and rights. | Preflight checked; run blocked. |
| S1 – Usable file container | Small CLI, create/open/status/close, RO, closed copy/restore; passphrase only, offline | SW-01 through SW-12; real target-platform tests and FE-02/AR-01 security decision. Only then eligible for valuable data. | Draft; format/integrity gate open. |
| S2 – Everyday container | Credential change, header backup/restore, possibly favorites/keyfiles after scope decision | Independent copies, old/new credentials, interruption safety and documented usage. | Open; do not start. |
| S3 – Devices and platforms | Non-system media, filesystems, other OSes, original GUI and portable use, optional read-only import | Real interoperability on each platform; separately authorize device operations; test recovery and privileges. | Deferred. |
| S4 – Extensions | Nesting per project; hidden volumes, system encryption, pre-boot and hidden OS as separate decisions | Explicit scope, threat model and independent acceptance per feature. | Deferred. |

**Dependency:** A successful S0 workflow with ordinary LUKS2/AES-XTS would demonstrate volume operations, not FE-02/FE-04/AR-01. S0 commits no durable format. Releasing with a departure from existing requirements would be a strategy change, not part of this chat. No further format-committing S1 implementation before the real S0 run and integrity decision. Hardware and Red Box requirements remain unchanged.

## 3. Historical feature matrix

Sources H1–H19 below: archived documentation (some chapters Windows-centric) and a contemporary 7.1a guide. Platform statements describe historical documentation, not current support. All Fully-Encrypted capabilities listed here are drafts, not proof of implementation or compatibility.

| ID / TrueCrypt task and behavior | Historical platform / source | Fully-Encrypted target | Milestone | Testable acceptance | Status / decision |
| --- | --- | --- | --- | --- | --- |
| TC-01 · Create a file-hosted volume | Windows/Linux/Mac OS X; H1–H4, H18 | New test file, fixed Linux backend; safe size and path checks | S0/S1 | Create; existing file unchanged, readable after restart (SW-01/02). | geplant / planned |
| TC-02 · Password and transparent normal file I/O | Windows/Linux/Mac OS X; H4, H19 | Interactive unlock and explicit mount; no secrets in argv | S0/S1 | SW-02/03/04: matching hashes, wrong secret leaves no mapping. | geplant / planned |
| TC-03 · Mount list, dismount, dismount all | Windows dokumentiert / documented; H4, H6 | Status and targeted close; bulk action only after safe ownership | S1/S2 | SW-05/06/07: duplicate, busy mount, no false success. | geplant / planned |
| TC-04 · Read-only; preferred mount point/drive letter | Windows dokumentiert / documented; H5, H9, H16 | Linux: block RO plus filesystem RO; explicit target | S1 | SW-05: write fails, container hash unchanged. | geplant / planned |
| TC-05 · Closed or separate encrypted backups | Plattformübergreifendes Konzept / cross-platform concept; H10 | Copy closed file, restore separate copy (no deniability claim) | S1 | SW-09: copy opens independently, payload hashes match. | geplant / planned |
| TC-06 · Change password/keyfiles; re-protect header | Windows dokumentiert / documented; H6, H7 | Passphrase change distinguishing key rewrap from actual key rotation | S2 | New secret opens; old one does not open current version; old backup still with old secret; comply with FE-05. | offen / open |
| TC-07 · Embedded or external header recovery; backup-header mount | Windows dokumentiert / documented; H5, H6 | Explicit backend recovery on copy; no silent repair | S2 | Corrupt copy readable after specified recovery; compare hashes; header backup alone insufficient. | offen / open |
| TC-08 · Keyfiles in addition or alone; token/smartcard keyfiles | Nicht-Systemvolumes / non-system volumes; H7 | Evaluate keyfile as separate profile only with evidence of value; no replacement for Red Box factors | S2 assessment | Missing/wrong file fails under approved policy; no alternate path defeating policy. | Umfang offen / scope open |
| TC-09 · Favorites, mount on logon/device arrival, hotkeys | Windows dokumentiert / documented; H9 | Start with favorites without saved secrets; assess automation separately | S2/S3 assessment | Only intended volumes; no stored secrets; visible failures and conflicts. | Umfang offen / scope open |
| TC-10 · Removable flag, timestamp behavior, cache, forced dismount | Windows dokumentiert / documented; H4–H6, H16 | Explicit options later; no password cache or forced/lazy unmount in initial scope | S2/S3 assessment | For each option document value and negative test; no data loss/misleading status. | Umfang offen / scope open |
| TC-11 · Encrypt non-system partition or removable device | Windows/Linux/Mac OS X; H2–H4, H18 | Separate device scope; device identity, explicit destructive confirmation | S3 | Disposable virtual drives first; then separately authorized platform acceptance. | zurückgestellt / deferred |
| TC-12 · Multiple filesystems; Windows, Linux and Mac OS X | H1, H3, H18 | Linux/ext4 first; other formats/OS with separate security/compatibility matrix | S3 | Open copy on second supported platform, read/write/close; compare hashes. | zurückgestellt / deferred |
| TC-13 · GUI and CLI; Windows portable/traveler disk with driver privileges | H4, H8, H16, H18 | CLI first; original GUI and portable/minimal-distribution use after backend qualification | S1/S3 | Offline CLI; test each GUI/portable variant on clean target incl. privileges/traces. | CLI geplant; Rest offen / CLI planned; rest open |
| TC-14 · Hidden volume and protection from outer writes | H11, H12 | Separate concept; no undetectability claim; not nesting | S4 assessment | Before implementation decide threat model, backup, write protection and evidence limits; isolated copies. | offen / open |
| TC-15 · Windows system encryption with pre-boot authentication | Windows; H13, H18 | Separate boot/update/recovery track, not a byproduct of file CLI | S4 assessment | Virtual test systems boot, recover after update/failure; scope explicitly approved. | offen / open |
| TC-16 · Rescue disk for bootloader, key/header recovery, emergency decryption | Windows-Systemverschlüsselung / system encryption; H14 | Separate rescue medium only with qualified system encryption | S4 assessment | Recover VM with damaged boot path using matching medium; test older media/secrets. | offen / open |
| TC-17 · Hidden operating system | Windows; H13, H15 | Independent scope decision; no promise | S4 assessment | Only if approved: separate threat, boot, backup and update model. | offen / open |
| FE-EXT-01 · Do not infer nesting from hidden volumes | Projektanforderung / project requirement | Outer and independent inner containers with separate data keys and secrets | S4 | Open outer; inner remain locked; backup/failures per AC-07. | geplant / planned |
| FE-EXT-02 · Reading historical containers is not feature parity | 7.1a; H1, H2 | Optional read-only import via maintained backend; no in-place conversion | S3 assessment | Known copy with fixtures/credentials only; original hash unchanged; payload hashes match. | offen / open |

## 4. S1 acceptance catalog (all open)

| ID | Expected observable behavior |
| --- | --- |
| SW-01 | Create new regular file exclusively; reject existing file, symlink, hardlink, block device, invalid size/path; no overwrite. |
| SW-02 | Correct test secret: mapping + mount with synthetic fixtures; file hashes equal after close, restart and reopen. |
| SW-03 | Wrong passphrase and prompt cancellation: non-success, no own mapping/mount/loop left; existing file unchanged. |
| SW-04 | No secret in argv, environment, log, history, diagnostics or temp files; inspect processes and synthetic sentinel during handoff; no caching. |
| SW-05 | RO on loop/mapper and filesystem (ext4 ro,noload); hash cleanly closed image before/after full run; write fails; no journal replay. |
| SW-06 | Duplicate inode (incl. alias/hardlink), concurrent processes, busy/nonempty/foreign mountpoint: deny, foreign resources unchanged. |
| SW-07 | Open handles prevent normal unmount; continue reporting active mount/mapping. After release unmount normally, close, verify; no force/lazy. |
| SW-08 | Interrupt at create/loop/mapping/mount boundaries; after SIGINT and abrupt termination identify own resources only; unknown state remains error; foreign unchanged. |
| SW-09 | Copy closed inactive image; verify completeness with hash, open separate copy RO (original closed), check all file hashes, close; no overwrite. |
| SW-10 | Reject foreign/truncated headers and unsupported profiles without format, repair or conversion; assess damaged redundant metadata separately; data tampering per integrity gate. |
| SW-11 | Disable VM networking after package install; repeat core workflow; own mounts, mappings and loops absent afterwards. No telemetry/accounts. |
| SW-12 | FE-02/FE-04/AR-01/TM-05: separately test header/policy edits, wrong container association, sector tamper/swap, truncated image, crash/journal and valid old states. Affected unauthenticated plaintext must not be exposed. Explicit rollback limits; no implied guarantee. |

## 5. Release rule and evidence

Record every test with ID, date, OS/kernel/backend/filesystem version, test image identity, inputs (no real secrets), expected/actual result, exit codes, observed mount/mapping/loop state, hashes of synthetic payloads and limits. Unit tests (validation, state machine, process arguments) are distinct from real backend and VM tests. Status: open, blocked, failed, passed; simulations are not operational evidence. S1 release requires independent restore, security review, documented usage, reproducible negative tests, and the decision in [Backend](./Fully-Encrypted-Software-Backend.en.md). No full TrueCrypt feature parity claim; notably TrueCrypt itself lacks authenticated payload encryption (H17).

**Not now:** hardware, multiple layers, GUI, Windows drivers, partition/system encryption. Future security profiles retain their own requirements. Hand off only the integrity/format decision and later demonstrated platform needs to strategy.

## 6. Historical sources (read or chapter reference, 28 Dec 2026)

- H1: [TrueCrypt version history](https://www.truecrypt.org/docs/version-history)
- H2: [Introduction and volume types](https://www.truecrypt.org/docs/truecrypt-volume)
- H3: [Supported operating systems](https://www.truecrypt.org/docs/supported-operating-systems)
- H4: [Main window and volume operations](https://www.truecrypt.org/docs/main-program-window)
- H5: [Mount options](https://www.truecrypt.org/docs/mounting-truecrypt-volumes)
- H6: [Program menu, passwords and headers](https://www.truecrypt.org/docs/program-menu)
- H7: [Keyfiles](https://www.truecrypt.org/docs/keyfiles)
- H8: [Portable mode](https://www.truecrypt.org/docs/truecrypt-portable)
- H9: [Favorites](https://www.truecrypt.org/docs/favorites)
- H10: [Backup guidance](https://www.truecrypt.org/docs/how-to-back-up-securely)
- H11: [Hidden volumes](https://www.truecrypt.org/docs/hidden-volume)
- H12: [Hidden volume protection](https://www.truecrypt.org/docs/hidden-volume-protection)
- H13: [System encryption](https://www.truecrypt.org/docs/system-encryption)
- H14: [Rescue disk](https://www.truecrypt.org/docs/rescue-disk)
- H15: [Hidden operating system](https://www.truecrypt.org/docs/hidden-operating-system)
- H16: [Command line (Windows syntax)](https://www.truecrypt.org/docs/command-line-usage)
- H17: [Authenticity and integrity](https://www.truecrypt.org/docs/authenticity-and-integrity)
- H18: [Contemporary training guide for 7.1a (University of Hertfordshire)](https://www.herts.ac.uk/__data/assets/pdf_file/0020/55460/truecrypt-guide-v7-1a.pdf)
- H19: [Introduction to transparent volume encryption](https://www.truecrypt.org/docs/)
