# Encryption Software Reference Study

**Project:** Fully-Encrypted  
**Document status:** Initial research baseline  
**Language:** English  
**Last updated:** 2026-11-04

## 1. Purpose

This document surveys encryption programs, operating-system facilities, encrypted filesystems, backup tools, and supporting technologies that may serve as references for Fully-Encrypted.

The purpose is not to select a codebase or prescribe a final architecture. It is to identify established concepts, useful features, security boundaries, operational lessons, and known limitations before the project defines its own requirements.

The surveyed systems solve different problems:

- full-system and full-volume encryption;
- encrypted partitions and removable media;
- portable encrypted container files;
- file- and directory-level encryption;
- cloud-synchronization-friendly vaults;
- encrypted application workspaces;
- single-file encryption and secure exchange;
- encrypted backups and snapshots;
- hardware-assisted unlocking and recovery;
- central policy and enterprise key escrow.

No single product is an ideal model for every category. Fully-Encrypted should therefore study several complementary designs and avoid forcing every use case into one storage format.

## 2. Important security boundaries

Before comparing features, several boundaries must remain explicit.

### 2.1 Data at rest versus data in use

Storage encryption primarily protects data when the encrypted storage is locked or the device is powered off. Once a volume or vault is unlocked, authorized applications can usually access plaintext. Malware running under the same user or with administrative privileges may also be able to read it.

Encryption software cannot by itself guarantee protection against:

- keyloggers;
- screen capture;
- malicious kernel drivers;
- compromised firmware;
- an attacker controlling the unlocked operating system;
- plaintext copied into temporary files;
- application autosave files outside the encrypted area;
- unencrypted swap, hibernation, crash dumps, or backups;
- secrets deliberately exported by an authorized user.

A future Fully-Encrypted threat model must state whether each mode protects against lost devices, stolen media, cloud providers, offline forensic inspection, malicious storage administrators, rollback attacks, or an already compromised endpoint.

### 2.2 Confidentiality versus integrity

Encryption can hide data without reliably detecting modification. Traditional sector encryption commonly uses XTS mode, which is suitable for confidentiality on random-access block devices but does not by itself authenticate every sector.

File-oriented vaults and backup repositories can more readily add authentication tags to files or blocks. Fully-Encrypted must distinguish:

- confidentiality;
- integrity;
- authenticity;
- freshness and rollback detection;
- availability.

No encryption product can prevent an untrusted storage provider from deleting all ciphertext. Protection against deletion requires backup, replication, or append-only controls rather than encryption alone.

### 2.3 Passwords versus cryptographic keys

A human password is not normally suitable as a direct encryption key. Secure systems use a password-based key derivation function to derive a key-encryption key. The actual random data-encryption key is then wrapped or protected by that derived key.

This separation permits:

- changing a password without re-encrypting all data;
- multiple passwords or tokens for one volume;
- recovery keys;
- hardware-backed key protectors;
- revoking an individual unlock method;
- controlled key rotation.

### 2.4 Recovery is part of security

A secure encryption system must define what happens when:

- a password is forgotten;
- a hardware token is lost;
- a TPM changes state;
- a volume header is damaged;
- an operating-system update affects boot measurements;
- a user leaves an organization;
- the owner dies or becomes unavailable;
- the storage device develops bad sectors.

Recovery must not silently create an unrestricted backdoor. It should be explicit, testable, auditable, and documented.

## 3. Evaluation dimensions

Each reference solution is evaluated against the following dimensions:

1. **Protection unit** — system disk, partition, volume, dataset, directory, file, object, or backup repository.
2. **Storage format** — monolithic container, block-device format, per-file ciphertext, encrypted object graph, or archive.
3. **Encryption scope** — content, filenames, directory structure, file sizes, timestamps, filesystem metadata, and free space.
4. **Integrity protection** — whether unauthorized modification is detected.
5. **Key hierarchy** — data keys, master keys, key-encryption keys, keyslots, recipients, and tokens.
6. **Password hardening** — supported password-based key derivation functions and configurable cost.
7. **Hardware integration** — TPM, Secure Enclave, smartcards, PKCS#11, FIDO2, and external key media.
8. **Recovery** — recovery keys, header backups, rescue environments, institutional recovery, and multi-party recovery.
9. **Portability** — supported operating systems, filesystems, removable media, and cloud providers.
10. **Automation** — command-line interface, library API, stable machine-readable output, and non-interactive operation.
11. **Operational safety** — locking, suspend handling, crash behavior, memory handling, backups, and migration.
12. **Transparency** — documentation, format specification, tests, audits, and reproducible builds.
13. **Licensing** — suitability for studying, linking, modifying, redistributing, or incorporating code.

Licensing must be verified separately before any code is copied. Being publicly readable on GitHub does not automatically make code compatible with the license chosen for Fully-Encrypted.

---

## 4. LUKS2 and cryptsetup

### 4.1 Role and scope

Linux Unified Key Setup version 2 is a block-device encryption format primarily managed by cryptsetup and implemented through the Linux device-mapper crypt target. It is a major reference for encrypted partitions, logical volumes, removable media, and Linux system disks.

The most important lesson from LUKS2 is not its user interface. It is the separation between encrypted data, a random volume key, and multiple independently managed ways to unlock that volume key.

### 4.2 Major functions

- Creation of encrypted block devices.
- Opening and closing encrypted mappings.
- Support for whole disks, partitions, logical volumes, RAID devices, and container files attached as loop devices.
- Multiple keyslots protecting the same volume key.
- Adding, changing, and removing passphrases without re-encrypting all user data.
- PBKDF2 and Argon2-based password hardening, depending on configuration and environment.
- Configurable cryptographic parameters.
- Detached headers, allowing metadata to be stored separately from ciphertext.
- Header backup and restoration.
- Conversion between supported LUKS formats subject to format restrictions.
- Online and offline reencryption.
- Resumable reencryption after interruption.
- Token metadata for external unlock mechanisms.
- Integration with initramfs and early boot.
- Integration with systemd, distribution installers, and enterprise provisioning.
- Library access through libcryptsetup.
- CLI support suitable for administration and automation.

### 4.3 Keyslots and token model

A LUKS volume contains a randomly generated volume key. Each active keyslot stores material that permits the volume key to be recovered using a particular passphrase or mechanism.

This design supports:

- separate credentials for different users;
- a normal password plus an emergency recovery key;
- replacement of a compromised password;
- token-assisted unlocking;
- migration from one password-hardening policy to another;
- revocation of one credential without rewriting the entire data area.

LUKS2 tokens add extensible metadata that can associate external mechanisms with keyslots. The mechanism itself may live in userspace, allowing the on-disk format to remain relatively general.

### 4.4 Hardware-backed unlocking

systemd-cryptenroll demonstrates how LUKS2 volumes can be connected to:

- TPM 2.0;
- FIDO2 security tokens;
- PKCS#11 smartcards and hardware security modules;
- recovery keys.

Hardware enrollment is particularly relevant to Fully-Encrypted, but the policy semantics must be carefully designed. For example, enrolling TPM and FIDO2 methods in separate keyslots normally creates alternative unlock paths rather than automatically requiring both factors together.

### 4.5 Reencryption and migration

LUKS2 supports in-place encryption, decryption, and reencryption. Resilience modes and journaling strategies help make long-running transformation operations recoverable.

This is a valuable architectural model. Fully-Encrypted should treat migration as a durable state machine with checkpoints rather than as one irreversible operation.

### 4.6 Integrity-related facilities

cryptsetup is accompanied by facilities such as dm-integrity and dm-verity:

- dm-integrity can provide additional per-sector integrity metadata;
- dm-verity provides read-only verified block devices, commonly used for immutable system images;
- authenticated disk-encryption configurations are possible but introduce performance, storage, discard, and recovery trade-offs.

Fully-Encrypted must not describe conventional block encryption as authenticated unless authentication is actually implemented and verified.

### 4.7 Limitations and lessons

- LUKS is primarily Linux and block-device oriented.
- Cross-platform portability is limited.
- Metadata and device size remain visible.
- A damaged header can make all data inaccessible without a valid backup.
- Hardware-token enrollment policies are easy to misunderstand.
- An unlocked mapping is visible to the operating system like a normal block device.

### 4.8 Relevant lessons for Fully-Encrypted

- Separate the volume key from user credentials.
- Permit multiple independent key protectors.
- Make recovery explicit.
- Version metadata from the beginning.
- Design migrations to resume safely.
- Support detached metadata as an optional high-security mode.
- Provide both a library boundary and a stable administrative CLI.
- Document exactly what each token protects and whether factors are combined with AND or OR semantics.

**Primary references:**

- [cryptsetup project](https://gitlab.com/cryptsetup/cryptsetup)
- [cryptsetup FAQ](https://gitlab.com/cryptsetup/cryptsetup/-/blob/main/FAQ.md)
- [systemd-cryptenroll](https://www.freedesktop.org/software/systemd/man/latest/systemd-cryptenroll.html)

---

## 5. VeraCrypt

### 5.1 Role and scope

VeraCrypt is an on-the-fly encryption system derived from the earlier TrueCrypt design. It supports encrypted container files, partitions, removable media, and system encryption on supported Windows configurations.

It is an important reference for user-visible behavior, portable containers, compatibility, hidden volumes, rescue procedures, and cross-platform operation.

### 5.2 Major functions

- Creation of encrypted container files that mount as virtual disks.
- Encryption of non-system partitions and complete storage devices.
- Windows system-partition and system-drive encryption.
- On-the-fly encryption and decryption.
- Support for Windows, Linux, macOS, and selected BSD environments, with platform-specific differences.
- Graphical and command-line interfaces.
- Mounting volumes on selected drive letters or mount points.
- Automatic and favorite-volume mounting.
- Read-only mounting.
- Volume header backup and restoration.
- Keyfiles.
- Password cache controls.
- Hotkeys and automatic dismount policies.
- Hidden volumes.
- Hidden operating-system functionality on applicable legacy configurations.
- Rescue media for supported system-encryption scenarios.
- Benchmarking of cryptographic algorithms.
- Portable mode on supported Windows systems, subject to driver privileges.
- Smartcard and security-token integration through PKCS#11 for supported uses.
- RAM-encryption and memory-protection options on supported platforms.
- Support for multiple encryption algorithms and algorithm cascades.
- Password hardening through configurable KDF parameters, including PIM and newer KDF choices in current releases.

### 5.3 Container model

A container is a regular host file containing an encrypted virtual volume. When mounted, the operating system sees the decrypted content through a virtual block device.

Advantages include:

- simple copying and archiving;
- portability between compatible systems;
- use on existing filesystems;
- independence from a dedicated partition.

Disadvantages include:

- cloud synchronization may retransmit large changed regions;
- the host filesystem exposes container size and timestamps;
- container corruption can affect a large amount of data;
- free-space management occurs inside the container;
- the host must have suitable mounting software and privileges.

### 5.4 Hidden volumes and plausible deniability

A hidden volume can be placed inside apparently unused space of an outer encrypted volume. Different credentials open the outer or hidden content.

This is a sophisticated feature, but it depends on strict operational rules. Writing to the outer volume without hidden-volume protection can overwrite hidden data. Backups, SSD behavior, system traces, application history, and external observations may also weaken plausible deniability.

Fully-Encrypted should not promise plausible deniability merely because ciphertext appears random. It must define the adversary, operational requirements, and evidence that may exist outside the encrypted medium.

### 5.5 Keyfiles and multi-component credentials

Keyfiles can supplement a password. This encourages physical separation of factors, but usability and recovery require care:

- losing a required keyfile may permanently lose access;
- copying a keyfile converts possession into multiple equivalent copies;
- a keyfile is not automatically a hardware-bound factor;
- users must understand whether password and keyfile are both required.

### 5.6 System encryption

System encryption requires integration with the boot process, disk layout, firmware mode, operating-system upgrades, hibernation, crash dumps, recovery media, and driver signing.

This makes it fundamentally more complex than mounting a user-space vault. Fully-Encrypted should not treat system encryption as merely another checkbox in an early release.

### 5.7 Limitations and lessons

- The codebase is historically grown and spans GUI, native cryptography, drivers, boot code, and platform-specific layers.
- The inherited licensing requires careful legal analysis.
- Platform capabilities are not identical.
- XTS-style block encryption does not by itself provide complete authenticated-storage semantics.
- Hidden-volume security depends heavily on operational behavior.
- Custom Windows drivers require signing, release engineering, and long-term compatibility testing.

### 5.8 Relevant lessons for Fully-Encrypted

- Preserve portable encrypted-volume workflows.
- Provide explicit header-backup and recovery guidance.
- Make mount state and lock state obvious.
- Treat emergency dismount as a first-class workflow.
- Separate portable-volume support from system-encryption support.
- Test every supported format against independent known-answer fixtures.
- Document metadata leakage and plausible-deniability assumptions honestly.
- Avoid inheriting architecture solely for historical compatibility.

**Primary references:**

- [VeraCrypt source repository](https://github.com/veracrypt/VeraCrypt)
- [VeraCrypt documentation](https://veracrypt.io/en/Documentation.html)
- [VeraCrypt volume format specification](https://veracrypt.io/en/VeraCrypt%20Volume%20Format%20Specification.html)

---

## 6. Cryptomator

### 6.1 Role and scope

Cryptomator is a file-oriented encryption system designed especially for data synchronized through cloud-storage providers. Instead of storing one large encrypted disk image, it stores encrypted representations of individual files and directories.

This design is well suited to synchronization systems that detect changes per file.

### 6.2 Major functions

- Creation of encrypted vaults inside ordinary directories.
- Local encryption before data reaches the cloud provider.
- Desktop support for major operating systems.
- Mobile applications.
- Virtual filesystem access to unlocked content.
- Encryption of file contents.
- Encryption of filenames.
- Protection of directory relationships through the vault structure.
- Password-based unlocking.
- Recovery-related facilities and documented master-key handling.
- Vault-format versioning and migration.
- Cloud-provider independence.
- Multi-user and organizational scenarios through Cryptomator Hub.
- Zero-knowledge-oriented server design in supported Hub workflows.
- Documentation of security targets, architecture, and known metadata leakage.
- Verification guidance for installers and releases.

### 6.3 Synchronization-friendly storage

Each plaintext file is represented by encrypted vault objects. Changing one file generally changes only the corresponding encrypted objects rather than a complete monolithic container.

This enables:

- incremental synchronization;
- conflict detection at smaller granularity;
- use with local cloud-sync clients;
- storage on untrusted remote services.

The trade-off is that the remote observer can still learn some information, such as object counts, ciphertext sizes, modification patterns, and access timing, depending on the format and workflow.

### 6.4 Key architecture

Cryptomator documents a master-key design in which password-derived material protects random master keys. This supports changing a password without encrypting every file again, provided the master keys remain unchanged and are securely rewrapped.

The project is also a useful reference for:

- explicit vault-format versions;
- migration between versions;
- separating vault configuration from key-protection details;
- documenting failure behavior if structural metadata is lost.

### 6.5 Security documentation

Cryptomator is exemplary in describing its security target. It does not rely on hiding the fact that encryption is used, and it explicitly distinguishes protection against an untrusted storage provider from protection against malware on an unlocked client.

### 6.6 Limitations and lessons

- It is not a replacement for full-disk encryption.
- An unlocked vault exposes plaintext to the local system.
- File count, approximate size, timing, and change patterns may remain observable.
- Synchronization conflicts can affect encrypted structural objects.
- Mobile and desktop filesystem integrations differ.
- Cloud deletion and rollback remain availability and freshness concerns.

### 6.7 Relevant lessons for Fully-Encrypted

- Offer a cloud-friendly vault mode separate from block containers.
- Encrypt filenames and directory relationships by default in that mode.
- Version the format explicitly.
- Publish a precise security target.
- Keep server-side coordination zero-knowledge where feasible.
- Design migrations before the first public format release.
- Explain metadata leakage in the user interface rather than only in technical documentation.

**Primary references:**

- [Cryptomator documentation](https://docs.cryptomator.org/)
- [Cryptomator security architecture](https://docs.cryptomator.org/security/architecture/)
- [Cryptomator security target](https://docs.cryptomator.org/security/security-target/)
- [Cryptomator vault format history](https://docs.cryptomator.org/misc/vault-format-history/)

---

## 7. gocryptfs

### 7.1 Role and scope

gocryptfs is a file-based encrypted overlay filesystem, primarily used on Unix-like systems through FUSE. It maps a plaintext mount directory to an encrypted backing directory.

Its relatively focused implementation makes it valuable as an architectural and testing reference.

### 7.2 Major functions

- Initialization of encrypted directories.
- Mounting encrypted backing storage as a plaintext filesystem.
- Per-file encryption.
- Authenticated content encryption.
- Filename encryption.
- Separate key derivation contexts for content and filenames.
- Password-based master-key protection.
- Configuration-file authentication.
- Read-only operation.
- Reverse mode, which presents an encrypted view of an existing plaintext directory.
- Deterministic encrypted backup workflows through reverse mode.
- Optional alternative cryptographic modes where supported.
- FIDO2-related integration options in current toolchains.
- CLI suitable for scripts and headless systems.
- Documented on-disk format.
- Filesystem tests and corruption-detection behavior.

### 7.3 Forward mode

In normal forward mode:

- encrypted files are stored in the backing directory;
- plaintext appears only through the mounted view;
- writes to the mounted view are encrypted into individual backing files.

This is suitable for cloud synchronization because changes are localized to affected files and blocks.

### 7.4 Reverse mode

Reverse mode exposes an encrypted read-only view of an existing plaintext tree without first creating a second permanent encrypted copy. A backup program can then copy the encrypted view to untrusted storage.

This is a valuable idea for Fully-Encrypted because it separates:

- the original working tree;
- the deterministic encrypted representation;
- the remote backup or synchronization target.

Reverse mode requires especially careful analysis of deterministic naming, change leakage, and backup consistency.

### 7.5 Integrity and corruption behavior

Authenticated file blocks allow many unauthorized modifications to be detected rather than silently producing altered plaintext. The file identifier and block position can be incorporated into authentication so that blocks cannot simply be moved without detection.

### 7.6 Limitations and lessons

- File sizes and change patterns remain visible to varying degrees.
- Filesystem semantics depend on FUSE and the host platform.
- Cross-platform desktop integration is less seamless than native volume encryption.
- Filename length expansion can cause practical limits.
- An attacker may delete or roll back encrypted files.
- Reverse mode has a different threat and metadata model from normal mode.

### 7.7 Relevant lessons for Fully-Encrypted

- Keep the first file-vault engine small and independently testable.
- Authenticate content blocks.
- Derive purpose-specific subkeys.
- Publish the file format.
- Consider a reverse or export view for encrypted backups.
- Make corruption errors explicit and machine-readable.
- Separate filesystem adaptation from cryptographic format logic.

**Primary references:**

- [gocryptfs repository](https://github.com/rfjakob/gocryptfs)
- [gocryptfs file format](https://github.com/rfjakob/gocryptfs/blob/master/Documentation/file-format.md)
- [gocryptfs manual](https://github.com/rfjakob/gocryptfs/blob/master/Documentation/MANPAGE.md)

---

## 8. CryFS

### 8.1 Role and scope

CryFS is a cryptographic filesystem designed for cloud storage. It aims to protect not only file contents and names, but also more structural metadata than many per-file encryption systems.

### 8.2 Major functions

- Local encryption before synchronization.
- FUSE-based plaintext mount.
- Encrypted backing directory.
- Encryption of file contents.
- Encryption of filenames.
- Concealment of directory structure.
- Concealment of exact individual file sizes through block storage.
- Storage of encrypted fixed-size or controlled-size blocks.
- Password-based vault unlocking.
- Cross-platform support subject to filesystem integration.
- Published design material and formal security analysis.
- Detection of many forms of ciphertext manipulation.

### 8.3 Block-object design

Rather than mapping each plaintext file directly to one obvious ciphertext file of related size, CryFS stores data and structural relationships as encrypted blocks. This can reduce leakage about:

- which blocks belong to a particular file;
- exact file sizes;
- directory relationships;
- recognizable file-tree shapes.

This model is particularly relevant when an adversary can repeatedly observe cloud storage and correlate changes.

### 8.4 Trade-offs

Greater metadata protection introduces costs:

- more storage objects;
- more metadata operations;
- potentially greater synchronization overhead;
- more complicated corruption and recovery behavior;
- more complex format implementation;
- reduced transparency when debugging damaged storage.

### 8.5 Relevant lessons for Fully-Encrypted

- Define metadata privacy levels rather than claiming that every mode hides everything.
- Consider a high-privacy cloud-vault profile.
- Treat directory structure and file-size leakage as explicit design dimensions.
- Balance metadata privacy against synchronization efficiency and repairability.
- Require external review before introducing a novel block graph or metadata-hiding format.

**Primary references:**

- [CryFS website](https://www.cryfs.org/)
- [How CryFS works](https://www.cryfs.org/howitworks)
- [CryFS repository](https://github.com/cryfs/cryfs)

---

## 9. Microsoft BitLocker

### 9.1 Role and scope

BitLocker is the native Windows volume-encryption system. It protects operating-system volumes, fixed data volumes, and removable media through BitLocker To Go.

It is primarily an integration and lifecycle reference rather than a source-code reference.

### 9.2 Major functions

- Full-volume encryption.
- Operating-system drive protection.
- Fixed data-drive encryption.
- Removable-drive encryption.
- Used-space-only or full-volume encryption.
- TPM-backed key protection.
- TPM plus PIN.
- TPM plus startup key.
- Startup keys on removable media.
- Password protectors for applicable data volumes.
- Recovery passwords and recovery keys.
- Automatic unlocking of selected data volumes.
- XTS-AES modes on current Windows systems.
- Secure Boot and measured-boot integration.
- Hibernation-aware boot protection.
- Recovery triggered by relevant platform changes.
- Central policy through Group Policy, MDM, Microsoft Entra ID, and Active Directory environments.
- Recovery-key escrow.
- PowerShell, WMI, and manage-bde administration.
- Status reporting and compliance integration.
- Key rotation and recovery-password management in managed environments.
- BitLocker Repair tooling for selected failure scenarios.

### 9.3 TPM and boot-chain integration

The TPM can release key material only when measured platform state matches policy. This can protect against offline disk removal and some boot-chain modification scenarios.

Adding a PIN can require user knowledge in addition to possession of the device and acceptable boot measurements.

This model demonstrates that hardware-backed unlocking is not just key storage. It is a policy about platform state, user presence, recovery, and update behavior.

### 9.4 Recovery lifecycle

BitLocker treats recovery as a central operational feature:

- a numerical recovery password can unlock a protected volume;
- recovery information can be escrowed;
- firmware, boot, or policy changes may trigger recovery;
- administrators can monitor protection and recovery state.

Fully-Encrypted should similarly make recovery testable before users depend on the encrypted data.

### 9.5 Limitations and lessons

- BitLocker is Windows-specific.
- Its implementation is closed source.
- Enterprise convenience can create complex trust relationships with directory and cloud services.
- Recovery-key escrow changes the trust model.
- Automatic device encryption may leave users unaware of where recovery information is stored.
- TPM-only operation may prioritize convenience over interactive authentication.

### 9.6 Relevant lessons for Fully-Encrypted

- Model protectors explicitly.
- Support hardware-backed and user-present unlock policies.
- Explain recovery triggers.
- Provide clear protection-status reporting.
- Make recovery-key location visible.
- Treat firmware updates and boot changes as normal lifecycle events.
- Keep enterprise escrow optional and explicit.

**Primary references:**

- [BitLocker overview](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/)
- [BitLocker recovery overview](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/recovery-overview)

---

## 10. Apple FileVault

### 10.1 Role and scope

FileVault is the native macOS volume-encryption experience. On modern Apple systems, it works with APFS encryption and platform security features.

Its strongest value as a reference is seamless integration with user login, recovery, secure hardware, and device management.

### 10.2 Major functions

- Encryption of the macOS startup volume.
- Integration with APFS encrypted volumes.
- Unlocking through authorized macOS users.
- Recovery-key generation.
- Recovery through configured account and key mechanisms.
- Integration with Apple silicon and T2 security architecture.
- Key handling tied to platform security.
- Institutional and managed-device recovery workflows.
- MDM configuration and recovery-key escrow.
- Recovery-key rotation in managed environments.
- User-interface integration with System Settings.
- Protection state reporting.
- Support for secure erase semantics through key destruction in relevant storage designs.

### 10.3 User and recovery model

Authorized users participate in unlocking the encrypted startup volume. This aligns disk unlocking with the login experience and reduces the conceptual burden for ordinary users.

The recovery key remains essential when normal account-based unlocking fails. In managed deployments, organizations may escrow recovery information through device-management services.

### 10.4 Limitations and lessons

- FileVault is Apple-specific and closed source.
- Portability to other platforms is not a goal.
- Tight platform integration cannot be reproduced by a portable user-space application.
- Recovery through cloud-linked account facilities changes the trust boundary.
- Encryption cannot protect an already unlocked and compromised Mac.

### 10.5 Relevant lessons for Fully-Encrypted

- Reduce the number of separate authentication steps without obscuring the trust model.
- Integrate recovery into initial setup.
- Display which users can unlock a protected system.
- Support managed recovery without making it mandatory.
- Distinguish portable-vault goals from native-system integration.

**Primary reference:**

- [Apple Platform Security: volume encryption with FileVault](https://support.apple.com/guide/security/volume-encryption-with-filevault-sec4c6dc1b6e/web)

---

## 11. fscrypt

### 11.1 Role and scope

fscrypt is the Linux kernel filesystem-encryption framework used by filesystems including ext4 and F2FS. It encrypts individual directory trees and their descendants while retaining the underlying filesystem.

It is a reference for native per-directory encryption and per-file key derivation.

### 11.2 Major functions

- Encryption policies applied to directory trees.
- Encryption of regular-file contents.
- Filename encryption.
- Per-file keys derived from a master key.
- Random per-inode nonces.
- Multiple master keys.
- Locked directory trees without unmounting the entire filesystem.
- Hardware-wrapped-key support on suitable platforms.
- Policy versioning.
- Kernel implementation with userspace key management.
- Compatibility with normal filesystem allocation, quotas, and storage management.
- Use by higher-level tools and operating-system components.

### 11.3 Key hierarchy

A master key is supplied by userspace. The kernel derives per-file keys, preventing direct reuse of the same content-encryption key for every file.

The kernel documentation explicitly warns that userspace must not use a low-entropy password directly as a master key. Password stretching and master-key wrapping remain userspace responsibilities.

### 11.4 Metadata boundaries

Filesystem-level encryption does not automatically hide every filesystem property. Depending on filesystem and policy, an observer may still learn:

- inode and allocation information;
- approximate file sizes;
- timestamps;
- directory population;
- access and modification patterns;
- filesystem-wide metadata.

### 11.5 Relevant lessons for Fully-Encrypted

- Separate format logic from password handling.
- Derive per-object keys using explicit contexts.
- Version encryption policies.
- Permit independently lockable directory trees.
- State clearly which filesystem metadata remains visible.
- Do not present directory encryption as equivalent to complete volume encryption.

**Primary reference:**

- [Linux kernel fscrypt documentation](https://docs.kernel.org/filesystems/fscrypt.html)

---

## 12. OpenZFS native encryption

### 12.1 Role and scope

OpenZFS native encryption protects datasets within a ZFS storage pool. It combines encryption with snapshots, clones, replication, checksumming, compression, quotas, and dataset administration.

It is a strong reference for server storage, encrypted replication, hierarchical key management, and operational separation between storage administration and plaintext access.

### 12.2 Major functions

- Dataset-level encryption.
- Encryption roots and descendant datasets.
- Raw keys, hexadecimal keys, and passphrases.
- Configurable key locations.
- Loading and unloading keys independently of pool import.
- Inheritance of encryption properties.
- Encrypted snapshots and clones.
- Raw encrypted send and receive.
- Replication without exposing plaintext to the receiving system.
- Checksumming and normal ZFS integrity facilities.
- Compression before encryption.
- Quotas and reservations.
- Key changes without necessarily rewriting all stored data, depending on operation.
- Delegation of storage operations while keys remain unavailable.

### 12.3 Raw replication

Raw send can transfer encrypted dataset representations while preserving encryption. This permits a backup server to store and replicate data without possessing the decryption key.

This separation is highly relevant to Fully-Encrypted backup and remote-storage modes.

### 12.4 Metadata boundaries

Not all pool and dataset metadata is secret. Storage topology, dataset properties, snapshot presence, allocation statistics, and traffic patterns may remain visible.

### 12.5 Relevant lessons for Fully-Encrypted

- Separate storage administration from decryption authority.
- Support encrypted replication where possible.
- Use hierarchical key scopes.
- Allow keys to be unloaded while storage remains online.
- Integrate snapshot and backup semantics with encryption rather than treating them as unrelated features.

**Primary reference:**

- [OpenZFS encryption properties](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html)

---

## 13. age

### 13.1 Role and scope

age is a modern file-encryption format, CLI, and library designed for simplicity, secure defaults, streaming, and Unix-style composition.

It is not a mounted filesystem, but it is an excellent reference for small interfaces and recipient-based encryption.

### 13.2 Major functions

- Encryption to one or more recipients.
- Native X25519 recipients.
- Passphrase-based encryption.
- Support for selected SSH recipient keys.
- Streaming encryption and decryption.
- Optional ASCII armor.
- Plugin mechanism for additional recipient types.
- Command-line composition through standard input and output.
- Library implementations.
- Publicly documented format.
- Small explicit keys.
- Deliberately limited configuration surface.
- Separation of encryption from digital signatures.

### 13.3 Recipient model

A random file key encrypts the payload. The file header contains one or more recipient stanzas that allow authorized recipients to recover the file key.

This model supports:

- one encrypted payload for several recipients;
- adding organizational recipient types through plugins;
- public-key workflows without a large certificate framework;
- streaming large files.

### 13.4 Design restraint

age deliberately avoids becoming a complete identity, trust, signature, compression, or archive-management system. This restraint reduces configuration ambiguity.

### 13.5 Limitations and lessons

- age encrypts files or streams, not mounted workspaces.
- It does not hide surrounding filesystem metadata.
- It does not define a complete multi-file vault.
- Encryption does not imply sender authentication.
- Recipient-key lifecycle remains an external responsibility.

### 13.6 Relevant lessons for Fully-Encrypted

- Prefer small, composable CLI commands.
- Minimize insecure options.
- Separate encryption, signatures, compression, and archiving.
- Use a random content key plus recipient wrappers.
- Publish an interoperable format.
- Permit plugins without allowing plugins to bypass security policy silently.

**Primary references:**

- [age repository](https://github.com/FiloSottile/age)
- [age format specification](https://age-encryption.org/v1)
- [C2SP age specification](https://c2sp.org/age)

---

## 14. Tomb

### 14.1 Role and scope

Tomb is a GNU/Linux tool that builds a user-oriented encrypted-folder workflow on established Linux components such as dm-crypt, LUKS, loop devices, and standard filesystems.

It is especially useful as a reference for workflows around encrypted application spaces.

### 14.2 Major functions

- Creation of encrypted container files.
- Separate key files.
- Password protection of key files.
- Encouragement of physical separation between key and data.
- Opening and closing encrypted storage.
- Emergency slam-close behavior.
- Process handling when a tomb is closed.
- Bind hooks that expose selected files and directories at application-specific locations.
- Hooks for starting applications with profiles located inside encrypted storage.
- Warnings related to swap and operating conditions.
- Methods for hiding a key within other files.
- Optional GnuPG-based key workflows.
- Multi-party key splitting through companion concepts.
- Scriptable CLI behavior.
- Use of established kernel encryption rather than an independent cryptographic implementation.

### 14.3 Workspace concept

Tomb can bind selected internal paths into normal user locations. An encrypted workspace can therefore contain:

- a browser profile;
- mail data;
- application configuration;
- private keys;
- project documents;
- temporary working state.

Opening the workspace activates the required bindings; closing it removes access.

### 14.4 Limitations and lessons

- It is Linux-specific.
- Hook execution expands the trusted code surface.
- Hiding a key in an image is not equivalent to strong hardware-backed storage.
- Processes may retain plaintext or keep files open.
- A container remains vulnerable to deletion and rollback.
- Scripts must treat quoting, permissions, race conditions, and process discovery carefully.

### 14.5 Relevant lessons for Fully-Encrypted

- Treat encrypted workspaces as a first-class mode.
- Separate data from unlock material.
- Provide pre-open and post-close hooks under strict policy.
- Offer an emergency lock action.
- Show which processes prevent a clean lock.
- Never claim that closing storage erases plaintext already copied elsewhere.

**Primary references:**

- [Tomb website](https://dyne.org/software/tomb/)
- [Tomb manual](https://dyne.org/docs/tomb/)

---

## 15. restic

### 15.1 Role and scope

restic is an encrypted backup program designed to store snapshots in local or remote repositories, including repositories controlled by an untrusted storage administrator.

It is a reference for encrypted backup structure, content addressing, deduplication, verification, and repository maintenance.

### 15.2 Major functions

- Encrypted backup repositories.
- Authenticated stored data.
- Snapshot creation.
- Incremental backups.
- Deduplication.
- Compression in current repository formats.
- Local and multiple remote backends.
- Repository locking.
- Indexes and content-addressed storage.
- Multiple repository passwords or keys.
- Integrity checking.
- Restore operations.
- Snapshot retention and removal policies.
- Pruning of unreferenced data.
- Mounting snapshots for browsing on supported systems.
- Append-only deployment patterns through suitable backends.
- Automation-friendly CLI.
- Separation between backup client and storage backend.

### 15.3 Encryption and deduplication

Backup chunks are encrypted and authenticated before storage. Deduplication identifiers and repository structures must be designed so the client can find repeated content without giving the storage provider plaintext access.

This illustrates the tension between privacy and deduplication:

- stable content identity improves storage efficiency;
- observable repetition may leak relationships if identifiers are not protected;
- key compromise affects the whole repository;
- revocation may require substantial rewriting.

### 15.4 Verification and repair

restic distinguishes between successful command completion and repository health. It provides checking operations and repository maintenance.

Fully-Encrypted should likewise provide explicit verification rather than assuming that readable ciphertext implies healthy storage.

### 15.5 Limitations and lessons

- A backup repository is not a live working filesystem.
- An attacker may delete or roll back repository data.
- Key revocation and complete rekeying can be expensive.
- Prune operations require careful interruption safety.
- Retention mistakes can permanently remove recovery points.

### 15.6 Relevant lessons for Fully-Encrypted

- Include encrypted backup as a separate mode.
- Authenticate stored objects.
- Design verification and repair commands from the beginning.
- Separate retention policy from encryption policy.
- Support untrusted storage servers.
- Document key-revocation limitations.
- Consider append-only credentials for backup writers.

**Primary references:**

- [restic website](https://restic.net/)
- [restic design document](https://github.com/restic/restic/blob/master/doc/design.rst)
- [restic encryption documentation](https://github.com/restic/restic/blob/master/doc/070_encryption.rst)

---

## 16. DiskCryptor

### 16.1 Role and scope

DiskCryptor is an open-source Windows drive-encryption system. It is useful as a reference for Windows-specific partition encryption, bootloaders, external media, RAID environments, and native driver integration.

### 16.2 Major functions

- Transparent encryption of disk partitions.
- Encryption of Windows system partitions.
- Pre-boot authentication.
- UEFI and GPT support in current project versions.
- Legacy MBR boot support.
- AES, Twofish, and Serpent options and combinations.
- Hardware AES acceleration.
- Keyfiles.
- External boot media options.
- External USB storage support.
- Dynamic-disk support.
- Large-sector and hardware-RAID scenarios.
- TRIM support according to project documentation.
- Automatic mounting.
- Hotkeys.
- Command-line administration.
- Header or metadata backup operations.
- Encryption of optical-media images in supported workflows.
- Open-source driver and bootloader code.

### 16.3 Limitations and lessons

- The system is Windows-only.
- Secure Boot is not supported out of the box; users may need to manage their own signing and firmware keys.
- Kernel-driver and bootloader maintenance is expensive.
- Compatibility claims require testing across Windows builds, firmware, storage controllers, RAID, sleep, hibernation, and recovery.
- Algorithm choice and cascades can complicate the interface without necessarily improving the complete system.

### 16.4 Relevant lessons for Fully-Encrypted

- Study the boundary between service, driver, bootloader, and UI.
- Keep system encryption separate from portable vault development.
- Treat driver signing and Secure Boot as product requirements.
- Build a hardware and firmware compatibility matrix.
- Provide metadata backup before destructive operations.
- Avoid presenting a long cipher list as a substitute for sound architecture.

**Primary references:**

- [DiskCryptor website](https://diskcryptor.org/)
- [DiskCryptor technical documentation](https://diskcryptor.org/technical-aspects/)
- [DiskCryptor compilation guidance](https://diskcryptor.org/compilation/)

---

## 17. Additional reference systems

The following systems are not necessarily primary implementation candidates, but they contain useful ideas or historical lessons.

### 17.1 rclone crypt

rclone crypt adds client-side encryption to many remote-storage backends supported by rclone.

Useful reference points include:

- backend-independent remote abstraction;
- encryption layered above storage transport;
- filename encryption;
- directory-name handling;
- streaming upload and download;
- interoperability with many object and cloud services;
- configuration portability.

Lessons for Fully-Encrypted:

- define a clean storage-provider interface;
- avoid embedding provider-specific logic into the cryptographic format;
- make remote capabilities discoverable;
- distinguish confidentiality from remote versioning and deletion protection.

Reference: [rclone crypt documentation](https://rclone.org/crypt/)

### 17.2 BorgBackup

BorgBackup combines encrypted backup repositories, deduplication, compression, authenticated encryption modes, archives, pruning, and repository checking.

It is useful for comparing:

- encryption mode choices;
- deduplication and confidentiality;
- repository keys versus passphrase-protected key files;
- local and remote repository operation;
- append-only server restrictions;
- authenticated archive metadata.

Reference: [BorgBackup documentation](https://borgbackup.readthedocs.io/)

### 17.3 Windows Encrypting File System

EFS provides per-file encryption integrated with NTFS and Windows user certificates.

Useful concepts include:

- per-file encryption keys;
- certificate-based wrapping for one or more authorized users;
- data-recovery agents;
- transparent access under a logged-in identity;
- integration with filesystem operations.

Important warnings include:

- user-profile and certificate backup are critical;
- administrator and account compromise affect the trust model;
- copying files to incompatible filesystems can remove protection;
- transparent access can make protection state unclear to users.

Reference: [Microsoft EFS documentation](https://learn.microsoft.com/en-us/windows/win32/fileio/file-encryption)

### 17.4 KDE Plasma Vaults and zuluCrypt

Graphical frontends that manage multiple encryption backends demonstrate the value of a backend-neutral user interface.

Useful concepts include:

- engine capability discovery;
- consistent create, open, close, and status workflows;
- desktop notifications;
- automatic lock triggers;
- backend-specific warnings;
- separating UI lifecycle from encryption implementation.

Fully-Encrypted may eventually use a similar provider model, but it must not hide meaningful security differences behind a falsely uniform interface.

References:

- [KDE Plasma Vault](https://invent.kde.org/plasma/plasma-vault)
- [zuluCrypt project](https://mhogomchungu.github.io/zuluCrypt/)

### 17.5 LibreCrypt and FreeOTFE

FreeOTFE and its successor work are historically relevant for:

- modular cipher and hash drivers;
- Windows encrypted volumes;
- compatibility with selected Linux volume formats;
- removable media;
- smartcard and PKCS#11 concepts;
- plugin-oriented cryptographic architecture.

They are more valuable as historical and compatibility studies than as an assumed modern security baseline. Driver age, platform compatibility, maintenance status, and security findings must be reviewed before any reuse.

Reference: [LibreCrypt documentation archive](https://librecrypt.tdksoft.co.uk/)

### 17.6 EncFS and eCryptfs

EncFS and eCryptfs are historically important file-based encryption systems. They should be studied partly as cautionary examples.

Relevant lessons include:

- metadata leakage can undermine an apparently encrypted tree;
- repeated observation of file changes matters;
- filename encoding creates length and compatibility problems;
- old format decisions become difficult to replace;
- transparent per-file encryption is operationally convenient but not equivalent to full-volume protection;
- security claims must be revisited as cryptanalysis and usage patterns evolve.

They should not be adopted as the default new Fully-Encrypted format without a fresh security assessment.

### 17.7 GnuPG

GnuPG provides public-key encryption, symmetric encryption, signatures, keyrings, smartcard integration, trust models, and extensive interoperability.

It is useful for studying:

- recipient-based encryption;
- detached signatures;
- hardware tokens;
- key revocation;
- offline master keys and subkeys;
- multi-recipient files.

It is also a lesson in interface complexity. Fully-Encrypted should avoid exposing a similarly large number of interacting concepts to ordinary users unless the workflow requires them.

Reference: [GnuPG documentation](https://www.gnupg.org/documentation/)

### 17.8 7-Zip and encrypted archives

Encrypted archive tools are useful for exchange and long-term packaging.

Relevant functions include:

- compression plus encryption;
- optional encryption of archive headers and filenames;
- password-based protection;
- broad portability;
- multiple files represented as one package.

An encrypted archive is not a live filesystem. Repeated editing may require full archive rewrites, and unsafe extraction can leave plaintext copies. Fully-Encrypted should therefore keep archive export separate from mounted vaults.

Reference: [7-Zip](https://www.7-zip.org/)

### 17.9 KeePass and secret managers

Password managers are not disk-encryption systems, but they offer useful lessons for:

- versioned encrypted database formats;
- password KDF tuning;
- composite keys;
- keyfiles;
- hardware-token integration;
- protected fields;
- clipboard expiration;
- auto-lock;
- database repair and backup;
- clear distinction between locked and unlocked states.

These ideas may inform Fully-Encrypted credential handling and unlock-session behavior, but a password database should not become the volume format.

---

## 18. Comparative feature matrix

The matrix is intentionally high level. Every cell must be verified against the exact version selected during a future implementation study.

| System | Primary unit | Portable container | File-level mode | Full-system mode | Filename protection | Integrity/authentication | Multiple unlock methods | Hardware integration | Cloud-friendly | Recovery model |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| LUKS2/cryptsetup | Block device | Via loop device | No | Linux | Through inner filesystem only | Optional/advanced | Yes | TPM2, FIDO2, PKCS#11 via integrations | Limited | Keyslots, recovery key, header backup |
| VeraCrypt | Volume/container | Yes | No | Windows | Through inner filesystem | Primarily block confidentiality | Password, PIM, keyfiles, token support | PKCS#11 in supported workflows | Limited for large containers | Header backup, rescue workflows |
| Cryptomator | File vault | No | Yes | No | Yes | Yes at vault-object level | Password and supported Hub workflows | Platform-dependent | Yes | Master-key and vault recovery processes |
| gocryptfs | Directory tree | No | Yes | No | Yes | Authenticated file blocks | Primarily password/config-based | Selected integrations | Yes | Configuration and master-key backup |
| CryFS | Encrypted block graph | No | Yes | No | Yes | Yes | Primarily password-based | Limited | Yes | Configuration backup |
| BitLocker | Windows volume | No | No | Windows | Through inner filesystem | Platform/block protection | Multiple protectors | TPM, PIN, USB key | No | Recovery password/key and escrow |
| FileVault | macOS startup volume | No | No | macOS | Through APFS | Platform-integrated | User and recovery mechanisms | Secure Enclave/T2 integration | No | Personal or managed recovery key |
| fscrypt | Directory tree | No | Yes | No | Yes | Mode-dependent confidentiality; not a complete authenticated vault | Userspace-managed master keys | Hardware-wrapped keys on supported systems | Possible but not designed for cloud object sync | Userspace responsibility |
| OpenZFS | Dataset | No | Dataset/file storage | Boot support depends on platform | Dataset contents | ZFS checksums plus encryption semantics | Key hierarchy | External key sources possible | Good for encrypted replication | Key backup and dataset administration |
| age | File/stream | No | Single file | No | No surrounding-name protection | Authenticated file format | Multiple recipients | Plugins and SSH-related workflows | Suitable for object transfer | Recipient-key backup |
| Tomb | LUKS container workflow | Yes | Through contained filesystem | No | Through inner filesystem | Inherited from backend | Password plus separate key file | External/GPG workflows | Limited | Key-file backup and optional key splitting |
| restic | Backup repository | No | Backup objects | No | Repository metadata encrypted according to format | Yes | Multiple repository keys | External secret handling | Yes | Repository keys and replicated backups |
| DiskCryptor | Windows partition | Limited workflows | No | Windows | Through inner filesystem | Primarily block confidentiality | Password and keyfile | External key media | No | Metadata backup and boot recovery |

---

## 19. Candidate capability groups for Fully-Encrypted

The research suggests that Fully-Encrypted should treat the following as separate capability groups.

### 19.1 Encrypted Volume

Typical uses:

- USB drives;
- partitions;
- portable container files;
- local high-capacity storage.

Reference systems:

- LUKS2;
- VeraCrypt;
- DiskCryptor.

Potential capabilities:

- create, open, close, inspect, back up header, restore header;
- multiple unlock protectors;
- read-only mount;
- emergency lock;
- safe removal;
- resumable migration;
- filesystem creation as a separate controlled step.

### 19.2 Encrypted Vault

Typical uses:

- cloud synchronization;
- network shares;
- selected directories;
- per-file incremental updates.

Reference systems:

- Cryptomator;
- gocryptfs;
- CryFS;
- fscrypt.

Potential capabilities:

- content and filename encryption;
- authenticated file blocks;
- metadata-privacy profiles;
- conflict detection;
- format migration;
- corruption verification;
- export and reverse views.

### 19.3 Encrypted Workspace

Typical uses:

- browser profiles;
- mail archives;
- development projects;
- private research notebooks;
- portable application state.

Reference systems:

- Tomb;
- desktop vault managers;
- portable encrypted containers.

Potential capabilities:

- application launch profiles;
- controlled path bindings;
- pre-open and post-close hooks;
- process-aware locking;
- temporary-directory policy;
- clipboard and recent-file hygiene;
- emergency slam-close.

### 19.4 Encrypted File Exchange

Typical uses:

- sending one document;
- publishing an encrypted release artifact;
- multi-recipient delivery;
- archival export.

Reference systems:

- age;
- GnuPG;
- encrypted archives.

Potential capabilities:

- recipient-based encryption;
- passphrase mode;
- streaming;
- armored output;
- detached signatures as a separate operation;
- safe archive packaging.

### 19.5 Encrypted Backup

Typical uses:

- local backup;
- off-site backup;
- untrusted server;
- immutable or append-only storage;
- disaster recovery.

Reference systems:

- restic;
- BorgBackup;
- OpenZFS raw replication;
- rclone storage adapters.

Potential capabilities:

- snapshots;
- authenticated objects;
- repository checking;
- append-only writer credentials;
- retention;
- replicated key-independent storage;
- documented restore drills.

### 19.6 Native System Protection

Typical uses:

- laptop theft protection;
- complete operating-system drive encryption;
- managed endpoint compliance.

Reference systems:

- BitLocker;
- FileVault;
- LUKS2 system encryption;
- DiskCryptor.

This is the most platform-specific and operationally expensive group. It should not be assumed to belong to the first Fully-Encrypted release.

---

## 20. Preliminary design principles derived from the survey

These principles are research conclusions, not yet binding architecture decisions.

1. **Do not invent cryptographic primitives.** Use established, reviewed primitives and libraries.
2. **Separate format from interface.** A GUI must not contain storage-format logic.
3. **Separate content keys from credentials.** Password changes should not normally require rewriting all data.
4. **Version every persistent format.** Include migration and rejection behavior.
5. **Authenticate where the storage model permits it.** Do not imply integrity when only confidentiality is provided.
6. **State metadata leakage explicitly.** Content, names, sizes, timestamps, structure, and access patterns are different dimensions.
7. **Design recovery before release.** Recovery must be tested, documented, and optional according to policy.
8. **Treat migration as a durable workflow.** Long-running operations need checkpoints, cancellation rules, and restart behavior.
9. **Keep unlock factors explicit.** Users must understand AND versus OR relationships.
10. **Minimize secret lifetime.** Avoid logs, command-line arguments, crash reports, and unnecessary caches.
11. **Provide an emergency lock.** Explain what it can and cannot erase.
12. **Use least privilege.** Separate privileged mounting or driver operations from the user interface.
13. **Do not require a custom kernel driver for the first prototype.** Prefer a user-space proof of architecture.
14. **Publish a threat model and format specification.**
15. **Build compatibility fixtures.** Maintain known volumes and corrupted samples for every supported version.
16. **Make verification routine.** Users need health checks before an emergency restore.
17. **Keep cloud coordination zero-knowledge where feasible.**
18. **Keep provider integrations outside the cryptographic core.**
19. **Treat system encryption as a distinct product boundary.**
20. **Require independent review before production security claims.**
21. **Prefer safe defaults over long cipher menus.**
22. **Never log passwords, keys, decrypted filenames, or sensitive mount metadata by default.**
23. **Make backup and recovery part of onboarding.**
24. **Document what remains after unlocking and closing.**
25. **Goal does not imply authorization.** Automation and agents must never obtain keys merely because they were asked to operate on protected data.

---

## 21. Recommended next research steps

Before selecting a codebase or programming language, the project should create the following documents:

1. **Use-case catalogue**
   - personal laptop;
   - USB drive;
   - cloud vault;
   - shared team vault;
   - portable workspace;
   - server dataset;
   - encrypted backup;
   - secure file exchange.

2. **Threat-model matrix**
   - lost device;
   - stolen removable media;
   - malicious cloud provider;
   - remote attacker;
   - local unprivileged attacker;
   - local administrator;
   - malware after unlock;
   - rollback or deletion;
   - coercion;
   - hardware failure.

3. **Metadata-leakage matrix**
   - content;
   - filename;
   - directory structure;
   - exact and approximate size;
   - timestamps;
   - object count;
   - change patterns;
   - mount history.

4. **Key-management requirements**
   - passwords;
   - recovery keys;
   - multiple users;
   - TPM;
   - FIDO2;
   - PKCS#11;
   - offline keys;
   - organizational escrow;
   - multi-party recovery.

5. **Format decision record**
   - adopt an existing format;
   - extend an existing format;
   - provide multiple backend engines;
   - define a new format only with strong justification and external review.

6. **License inventory**
   - code license;
   - documentation license;
   - format patents if relevant;
   - dependency licenses;
   - redistribution obligations;
   - naming and trademark restrictions.

7. **Prototype boundary**
   - likely a non-production user-space vault;
   - no system encryption;
   - no custom bootloader;
   - no unreviewed new cryptographic primitive;
   - disposable test data only.

## 22. Current conclusion

The most valuable primary references for the next phase are:

1. LUKS2 and cryptsetup for volume metadata, keyslots, tokens, and resumable reencryption.
2. VeraCrypt for portable containers, cross-platform workflows, recovery, and compatibility expectations.
3. Cryptomator for cloud-friendly vaults, format evolution, documentation, and usability.
4. gocryptfs for a focused user-space encrypted filesystem with authenticated file blocks.
5. CryFS for stronger metadata-concealment concepts.
6. BitLocker and FileVault for hardware integration, recovery, and complete endpoint lifecycle.
7. age for a minimal, composable file-encryption interface.
8. Tomb for encrypted-workspace workflows.
9. restic and OpenZFS for encrypted backup, verification, snapshots, and untrusted storage.

Fully-Encrypted should not yet be described as a replacement for any one of these systems. Its distinctive purpose must emerge from a documented combination of use cases, threat models, operational simplicity, portability, and maintainability.

The immediate goal is therefore research and architecture definition, not cryptographic implementation.
