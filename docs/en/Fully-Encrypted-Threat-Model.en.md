# Fully-Encrypted – Threat Model

**27 December 2026 · Architecture and acceptance draft**

[Deutsche Fassung](../de/Fully-Encrypted-Bedrohungsmodell.de.md)

## 1. Scope and protection goals

This model covers locally decryptable container files, their encrypted backups, and their unlock, replacement, and migration operations. It elaborates the [protection levels and mandatory checks](./Fully-Encrypted-Protection-Levels.en.md). Full-system disk encryption, multi-user sharing, and a central recovery service are outside the scope of this draft.

- **Confidentiality.** A locked container protects its contents and data keys even when the complete file is copied to another system. Enforcement depends on the selected unlock policy.
- **Integrity and binding.** The application verifies protected content and authorization data before use. Evidence must belong to the intended box and current operation. Determining the freshness of a fully intact older container is a separate protection goal.
- **Availability.** Defined spare and backup paths preserve access under the selected policy where possible. Permanent loss of a mandatory factor can make access permanently unavailable.
- **Data minimization.** Assets include plaintext, keys, passphrases, biometric raw samples and templates, authorization evidence, and enrollment records. External metadata such as file size, timestamps, and the existence of the container file may be visible.

## 2. Adversaries and assumptions

| Actor or event | Assumed capabilities |
| --- | --- |
| Holder of a container copy | Has the complete encrypted file and potentially several generations. Controls their own system, can use other software, and is unaffected by delay controls in the application. |
| Untrusted storage or backup service | Can read, copy, replace, withhold, and delete stored files. Controls timestamps and other unprotected metadata. |
| Person with partial access | May steal an external authenticator, know the passphrase, or gain access to an enrolled device. The model explicitly includes possession of two of the three Red Box factors. |
| Untrusted client, sensor, or input channel | Can supply untrusted requests or verification results to the protected component. The Red Box architecture must state the consequences of compromise for each component under consideration. |
| Loss, fault, or interruption | A device or factor becomes unavailable, a backup is incomplete, or a protection-level change is interrupted. |

The cryptographic methods, libraries, and protected components are assumptions of the model. The architecture must substantiate the specific trust assumptions. A fully compromised authorized endpoint during unlock or plaintext processing, physical destruction of all copies, and coercion of an authorized person are outside the protection guarantee. On an already unlocked system, plaintext confidentiality depends on that environment.

## 3. Data flows and trust boundaries

| Boundary | Data flow | Architectural requirement |
| --- | --- | --- |
| **VG-01 · Storage → container reader** | Ciphertext, format metadata, and authorization data from a filesystem, backup, or import. | Treat all inputs as untrusted until the relevant checks pass. Verify authenticity and binding to the container and unlock policy. |
| **VG-02 · User and authenticator → key release** | Container passphrase and fresh proof from the enrolled external device. | Bind proof to the intended operation, require active confirmation, and independently require the passphrase. |
| **VG-03 · Sensor and biometric processing → key release** | Evidence of the method used, the match, and the PAD result. | The release component needs a trusted capture and processing path. Origin, integrity, and freshness must be verifiable. |
| **VG-04 · Key release → plaintext processing** | Released key material or authorized access to it, followed by plaintext. | Specify the component that gains access, when access ends, and what the platform may store outside the container. |
| **VG-05 · Administration → enrollment, migration, and backups** | Changes to factors, protection levels, and their association with container versions. | Enforce the previous unlock policy, preserve consistent state transitions, and identify the consequences for historical copies. |

**The decisive Red Box boundary.** A person with a complete container copy, their own software, and two valid factors must still be unable to release the data key for the current box. A protected mechanism must jointly require the **container passphrase, an enrolled external hardware authenticator, and fresh iris or facial verification** for the same box and operation. The architectural evidence must cover every normal, administrative, and supported recovery path. Hardware or biometric evidence recorded during a previous unlock must not authorize a new operation. A client that merely displays the checks before an independently available key release fails this requirement.

## 4. Threats and verifiable mitigations

**Critical** indicates a potential violation of the chosen protection level or permanent data loss. **High** indicates material disclosure, tampering, or operational disruption. These ratings support prioritization and do not estimate likelihood. FE, RB, and AC refer to the IDs in the protection levels document.

| ID | Threat and priority | Expected mitigation and evidence |
| --- | --- | --- |
| TM-01 | Copy of a locked file or backup. The password-or-passphrase-only level is subject to offline guesses. **Critical** | Check FE-02 and FE-04 for stored data. The password-or-passphrase level depends on the strength of the chosen secret and key derivation. For hardware-bound levels, demonstrate that the hardware factor is actually required. |
| TM-02 | An alternative unlock, administrative, or backup path substitutes for a missing factor. **Critical** | Account for every path to the data key and reusable release material. For Red Box, omit each factor while the other two remain valid. Release must fail across all paths and for a copied file, including outside the normal interface (RB-01 through RB-06, AC-02 and AC-05). |
| TM-03 | Unauthorized biometric result from a photo, video replay, unapproved sensor, or untrusted image source. **Critical** | Evaluate presentation attack detection with liveness separately from capture path integrity. Only the tested combination of sensor, software, and platform can qualify. A generic user-verification signal can also represent a PIN (RB-03, RB-04, AC-03 and AC-04). |
| TM-04 | Stolen device, approval without user intent, or replayed or mismatched evidence. **Critical** | Demonstrate use of an enrolled external device, active confirmation, and binding to the specific box and current operation. Verify rejection of an unenrolled device or evidence that is old or belongs to a different operation (RB-02, RB-05). |
| TM-05 | Modified authorization data, substituted container components, or untrusted format input. **Critical** | Verify authenticated binding to the container, data, and unlock policy. Unknown formats and damaged or contradictory input must fail safely. Verify integrity before exposing the affected plaintext (FE-02, FE-04, AC-06). |
| TM-06 | Rollback to a fully valid older state or reappearance of a copy with a historical protection level. **Critical** | Test format and integrity verification separately from handling a valid old state. Automatic rollback detection requires trustworthy information about the expected state. A historical valid copy retains its former policy. Account for existing backups and any necessary key rotation during migration (FE-05, AC-08). |
| TM-07 | Opening an outer container exposes an inner container that should still be locked. **Critical** | Demonstrate independent data keys and unlock policies for each layer. Test with the outer container open and the inner one locked. Record visible metadata of the encrypted inner file (AC-07). |
| TM-08 | Plaintext or release material remains in caches, temporary files, previews, swap, hibernation, or crash dumps. **High** | For each platform, assess the storage locations the product can control, handling of key material, and termination of access on locking, crash, or resumption. Treat exports and copies outside the container as separate data (VG-04). |
| TM-09 | Disclosure of raw biometric samples, templates, or sensitive diagnostics. **High** | Require local matching in a protected component. Check containers, backups, and Fully-Encrypted logs for raw captures, templates, and reusable evidence (RB-08). |
| TM-10 | Factor loss, sensor failure, false rejection, deliberate lockout, deletion, or interrupted migration. **Critical** | Verify protected retry limits and failure behavior. Testable spare paths still require every mandatory factor type. An independent encrypted backup and a controlled restore exercise address storage loss. Disclose the consequences of permanent loss without an equivalent spare before setup (FE-01, RB-07, AC-01, AC-06 and AC-08). |
| TM-11 | Unauthorized enrollment, forced downgrade, or an unsuitable platform, application, or component version. **Critical** | Changes to factors, identity, or protection level require full authorization under the previous policy. Specify supported platform versions and component provenance. Include updates, device replacement, and deviations from approved versions in acceptance (FE-05, RB-03 and RB-04). |

## 5. Evidence before release

1. **Key paths and trusted components.** Architecture review identifies where key material originates, becomes available, and becomes inaccessible again for every supported storage location, unlock, migration, and restore. Every Red Box path must demonstrably depend on all three factors through architecture evidence and acceptance checks.
2. **Platform and biometrics.** For each approved combination, specify and evaluate the protected release component, eligible sensors, verifiable biometric mode, false acceptances, false rejections, and PAD. Updates may require renewed approval.
3. **State and recovery.** Evidence covers copied containers, historical and current backups, device replacement, and interrupted migrations. The product scope must specify whether automatic rollback detection is offered and where its trusted reference state would come from.
4. **Open architectural decisions.** Exact hardware and platform support, the protected key release mechanism, container format, key and session lifecycle, and biometric acceptance thresholds belong to the architecture design. Red Box is a planned protection mode pending evidence that the requirements are satisfied.

## References

- [Fully-Encrypted – Encryption Software Reference Study](./ENCRYPTION-SOFTWARE-REFERENCE.md)
- [OWASP Threat Modeling Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html)
- [NIST SP 800-111 – Guide to Storage Encryption Technologies for End User Devices](https://csrc.nist.gov/pubs/sp/800/111/final)
- [NIST SP 800-63B-4 – Authentication and Authenticator Management](https://pages.nist.gov/800-63-4/sp800-63b.html), guidance on authenticators and biometrics in the context of network authentication.
- [W3C Web Authentication Level 3](https://www.w3.org/TR/webauthn-3/), particularly User Verification and Authentication Factor Capability.
