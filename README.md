# Fully-Encrypted

[Deutsch](./README.de.md)

Fully-Encrypted is an open-source design project for **local encryption of files and portable workspaces**. Its starting point is a practical question: if someone copies a locked container or finds a lost backup drive, what exactly must they possess or prove before they can open it?

The user chooses the protection level when creating a container. A straightforward container can use a password or passphrase. A more sensitive workspace can require a registered hardware authenticator. The **Red Box** is the strictest planned profile. Opening it requires the container passphrase, an enrolled external hardware authenticator, and a fresh iris or facial verification. The project is working toward protection rules that remain effective when a locked container is copied or restored from backup.

**Project status.** The repository is in the design and evaluation phase. It contains requirements, a threat model, architecture drafts, a platform assessment, and a lab plan. There is no usable encryption application or container format release here yet. Hardware combinations discussed in the documents are candidates for evaluation.

**Software development (28 Dec 2026).** S0 feasibility is planned; environment preflight was possible, the actual backend run is blocked. Linux/cryptsetup is a lab candidate, not an approved format. Ordinary LUKS2 with AES-XTS does not satisfy the existing authenticated payload requirements. Security requirements remain binding; synthetic data only until acceptance.

## Choose a protection level for each container

| Planned level | Required to open | Typical use |
| --- | --- | --- |
| **Password or passphrase** | The container’s own secret. | An encrypted file or backup that needs to be portable across supported systems. |
| **Hardware-bound** | The container passphrase and an enrolled hardware authenticator. | A workspace whose opening should also require possession of a registered device. |
| **Hardware-bound with biometrics** | The container passphrase, an enrolled hardware authenticator, and an approved fresh biometric check. | A workspace where the user explicitly requires biometrics in addition to the other factors. |
| **Red Box** | The container passphrase, an enrolled **external** hardware authenticator with active confirmation, and fresh, approved iris or facial verification for the same operation. | A workspace whose unlock policy should hold even for a complete copy of the locked container. Offline unlock is planned on an enrolled, qualified platform. |

Containers can also be nested. The initial design allows an outer container with multiple independent inner containers. Each inner container has its own data key and access rules. For example, an outer container could hold a working archive and an inner Red Box could hold the few records that warrant hardware binding and a biometric check.

Biometrics always require the container passphrase in addition. Facial recognition is eligible only with an approved sensor path that demonstrates resistance to presentation attacks, including photos and recorded video.

## What makes the Red Box different

The application can show an unlock prompt. The enforcement belongs to a protected component that controls the data key. The Red Box design places that responsibility in a local, hardware-isolated component. It verifies all three factors for the same box and operation and provides session-bound access to authenticated data while retaining the unwrapped key inside its protected boundary.

For the reference lab, the project selected an **NXP i.MX 8M Plus EVK, OP-TEE, and external YubiKeys**. The design prioritizes a separate paired terminal for protected passphrase entry and trusted confirmation. Facial and iris sensor candidates are being assessed for a fresh result that the protected component can verify. The terminal, sensor integration, and complete offline release chain still need evidence. The two documents on the lab and trusted paths describe what would count as a successful result.

![Concept image of the Red Box terminal showing protected entry, a masked container passphrase, and a local keyboard](./docs/assets/red-box-passphrase-concept.png)

*Interface concept for protected passphrase entry on the separate terminal. Continue submits the entry for the current operation. Red Box also requires the enrolled YubiKey and fresh biometrics.*

## Security scope and recovery

- **Locked data.** The model covers local container files and encrypted backups, including copies an attacker can inspect on another system. It distinguishes integrity of a version from evidence that the version is the latest.
- **Open workspaces.** The authorized endpoint processes plaintext during a session. The trust assumptions for that endpoint matter, and excerpts, exports, or other copies outside a container need their own protection.
- **Loss and replacement.** A verified encrypted backup helps recover the stored container. Hardware-bound use can also depend on a working enrolled component or a spare provisioned in advance. Permanent loss of a required factor or the bound release component can make access impossible.
- **Metadata and biometrics.** External metadata such as file size can remain visible. Red Box is designed around local biometric matching in a protected component, with raw samples and templates kept out of Fully-Encrypted files, backups, and diagnostics.

The long-term research scope also considers volumes and other forms of cross-platform storage encryption. The current design work starts with locally decryptable container files so that protection, key management, and recovery can be specified and evaluated together.

## Read the design

| Start here when you want to understand | Document |
| --- | --- |
| Which rules a user can choose, and which checks Red Box requires | [Protection Levels and Red Box](./docs/en/Fully-Encrypted-Protection-Levels.en.md) |
| The attacker, the trust boundaries, and what can go wrong | [Threat Model](./docs/en/Fully-Encrypted-Threat-Model.en.md) |
| Which components handle data, authenticate users, and control keys | [Architecture and Key Release](./docs/en/Fully-Encrypted-Architecture.en.md) |
| Which existing platforms and devices are candidates for offline use | [Offline Platform Assessment](./docs/en/Fully-Encrypted-Red-Box-Platforms.en.md) |
| The reference bench, candidate sensors, and what to test | [Lab Setup and Sensor Comparison](./docs/en/Fully-Encrypted-Red-Box-Lab-Setup.en.md) |
| How passphrase entry and fresh biometric evidence reach OP-TEE | [Trusted Paths into OP-TEE](./docs/en/Fully-Encrypted-Red-Box-Trusted-Paths.en.md) |
| The dedicated terminal, its offline pairing, and the acceptance checks | [STM32 Red Box Lab Setup](./docs/en/Fully-Encrypted-Red-Box-STM32-Lab-Setup.en.md) |
| Existing encryption systems and the design questions they raise | [Encryption Software Reference Study](./docs/en/ENCRYPTION-SOFTWARE-REFERENCE.md) |
| How the software milestones and historical feature comparison are planned | [Software roadmap and TrueCrypt matrix](./docs/en/Fully-Encrypted-Software-Roadmap.en.md) |
| Which volume backend candidate and integrity limits apply to S0 | [ADR-SW-001 – backend and security boundaries](./docs/en/Fully-Encrypted-Software-Backend.en.md) |
| What the first lab preflight observed and how to perform the actual test | [S0 lab finding and next S1 slice](./docs/en/Fully-Encrypted-S0-Lab.en.md) |
| Which chat owns strategy, software, and Red Box hardware | [Chat responsibilities and initialization prompts](./docs/en/Fully-Encrypted-Chat-Responsibilities.en.md) |

The planned sequence starts with the portable password-or-passphrase container and verified recovery. Hardware-bound profiles follow when their enforcement has been qualified. Red Box requires evidence for the entire chain, from trusted input and capture through persistent key protection and offline recovery.

## Contributing

Reviews of the requirements, threat model, hardware assumptions, and acceptance criteria are welcome. Hardware findings are most useful when they distinguish vendor claims, results from individual components, and evidence for the complete trust chain. Include the relevant model, firmware, SDK, platform versions, and a source link. Use synthetic data for shared examples. Keep real credentials and biometric material out of public reports.

## License

The repository is published under the [MIT License](./LICENSE).
