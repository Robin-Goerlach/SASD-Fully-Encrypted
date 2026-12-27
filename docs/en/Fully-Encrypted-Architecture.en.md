# Fully-Encrypted – Architecture and Key Release

**27 December 2026 · Architecture draft**

[Deutsche Fassung](../de/Fully-Encrypted-Architektur.de.md)

## 1. Architectural decision

Fully-Encrypted separates the user interface, container processing, and key release. The initial scope is local container files with encrypted backups. The [protection levels](./Fully-Encrypted-Protection-Levels.en.md) and [threat model](./Fully-Encrypted-Threat-Model.en.md) specify the requirements and trust boundaries.

For **Red Box**, the target architecture is a **local, hardware-isolated release component** with protected state. It controls a non-exportable platform key and itself authorizes access to the data key. It jointly verifies the **container passphrase, an enrolled external hardware authenticator, and fresh iris or facial verification**. The platform key protects the release component and is distinct from the user’s external possession factor. The reference architecture supports offline unlock on an already provisioned, approved platform. Suitability of a specific platform remains to be demonstrated.

## 2. Components and responsibilities

| Component | Responsibility | Trust boundary |
| --- | --- | --- |
| Application and user interface | Guides setup, opening, and locking. Coordinates import, export, and backup. Displays required factors and state. | A success message from the interface is not release evidence. For Red Box, the application receives only session-bound access to authorized data. |
| Container I/O | Reads and writes versioned container data. Bounds resource use and input sizes before expensive operations. Coordinates versioned writes. | Files, headers, backups, and imported data are untrusted until checked. |
| Protection policy and key management | Binds the release policy, container identity, key generation, and permitted factors to the record. Manages creation, locking, and changes. | For Red Box, the authoritative policy and enrollment state are within the protected release component. |
| Protected release component | Controls the platform key, verifies factors, and performs authorized decryption or delegates it within the same approved trust boundary. | Isolated from the regular application process. Unwrapped data keys and reusable release material stay within this boundary. |
| External hardware authenticator | Uses an enrolled non-exportable key to prove possession for the current operation and requires active confirmation. | Its evidence applies to the intended operation. Sign-in or a touch without valid proof is insufficient. |
| Biometric component | Captures a fresh iris or facial sample and checks for a match and presentation attacks, including liveness. | Matching is local and protected. Raw captures and templates stay in the approved biometric system. |
| Cryptographic libraries and platform services | Provide established key derivation, authenticated encryption, key wrapping, and secure randomness. | Use maintained libraries and documented platform mechanisms. Algorithms, parameters, and the file format are specified separately. |

## 3. Container and key paths

**AR-01 · Data path.** Each container layer has an independently generated data key. Data encryption authenticates at least the data needed for reading, its association with the container, and relevant format information. The future format specification defines how ordering, membership, and completeness of data blocks are verified. A reader exposes only successfully authenticated regions according to the defined read semantics. Nested containers retain independent keys and unlock policies.

**AR-02 · Release path.** In the password-or-passphrase profile, password-based key derivation protects the wrapping of the data key. Argon2id as specified in RFC 9106 is the existing candidate. Hardware-bound profiles use a protected release path with a mandatory container passphrase and enrolled hardware. If biometrics are required for that profile, the protected path must enforce them as well. The concrete integration must demonstrably enforce the entire policy.

**AR-03 · Red Box key wrapping.** The protected boundary generates and manages the data key and protects its persistent representation with a key bound to that boundary. The box file contains ciphertext, authenticated release metadata, and the wrapped key. The protected component maintains the authoritative association between box, generation, permitted factors, and release policy. It verifies the container passphrase using protected, box-specific verification state and suitable key derivation. All three factor checks are required for any use of the wrapped key. Arbitrary application callers receive neither a generic unwrap operation nor an exportable data key. The file offers no independently usable passphrase verifier and no passphrase-only release path.

## 4. Red Box setup and unlock

| Step | Mandatory behavior |
| --- | --- |
| **AR-04 · Initial setup** | The protected component confirms that the platform version and devices are approved, enrolls the factor associations, and binds them to the box. Before confirmation, the app discloses device binding and permanent loss of access. The box is committed only after the full release path has been verified. A spare path selected during setup is also tested under the complete policy. |
| **AR-05 · Bind the operation** | The component verifies authorized container and release data and starts a fresh, short-lived operation. The operation is bound to the box, key generation, release policy, purpose, and requesting session. Opening and administrative changes are distinct purposes. |
| **AR-06 · Verify factors** | The component verifies the freshly entered container passphrase through an approved input path, current proof of possession with active confirmation, and the fresh result from the enrolled iris or facial method. It checks origin, method, binding, and freshness of the evidence. A platform PIN or generic user-verification signal cannot satisfy mandatory biometrics. The hardware authenticator may additionally require its own activation PIN. |
| **AR-07 · Authorized session** | After all checks pass, the component consumes the operation and permits the authorized access through an authenticated requesting session. Time-limited session-bound access takes the place of issuing the data key. Locking, cancellation, expiration, or loss of the trusted session ends authorization. Resuming after lock or restart requires a new complete operation. |
| **AR-08 · Failures and counters** | Missing or contradictory evidence and unapproved platforms keep the box locked. Red Box offers no weaker unlock path in these cases. Failed attempts are limited at the protected boundary. Restarting the app or using a copied file must not reset the authoritative counter. Diagnostics contain neither secrets nor reusable evidence. |

Platform qualification must cover the entire path from passphrase input and the biometric sensor to key use. A webcam is eligible when its specific sensor, processing software, platform, and protected release mechanism provide both PAD and a verifiable capture path. A generic WebAuthn user-verification signal can, for example, result from PIN verification. Hardware-backed keys with platform authentication are potential building blocks. The complete three-factor policy must be demonstrated for the whole integration. An authorized application sees the requested plaintext. A fully compromised authorized endpoint during plaintext processing is outside the stated protection boundary.

## 5. Backup, replacement, and migration

- **Backup and restore.** A backup contains the encrypted container and its release metadata. The architecture specification must identify what protected platform state must also be available for restoration. Restoring to the same functioning, enrolled release component requires the complete policy for the backed-up version. The container file alone does not transfer trust in the platform key to a new device.
- **Replacing individual factors.** A pre-enrolled spare authenticator or an alternate qualified biometric method can satisfy its respective factor. Unlock on the same release system still requires all three factor types. Later enrollment or a passphrase change requires a distinct operation with full authorization under the previous policy.
- **Failure of the release component.** The reference Red Box design is bound to an enrolled release component. Moving to a new device while the source still works requires full authorization and an approved destination component with a complete verified policy. The destination version is written using a new data key and committed only after full verification. Recovery after total failure of the source is eligible only if a pre-enrolled independent release component can be protected to the same level and its complete recovery path is verified. Permanent loss of the bound component without such a path makes the data inaccessible.
- **Versions and revocation.** Changes to factors or protection levels are prepared as a consistent new generation. Whenever a former release path could still recover the current data key, the new generation uses an independent data key and re-encrypts the data. An interruption must leave a valid state available. Historical copies retain their previous policy. Protected enrollment and retry state must resist resets. Automatic detection of older valid container states across independent devices requires a trustworthy reference state and remains a separate decision.

## 6. Architecture acceptance and open decisions

| ID | Evidence expected before product release of Red Box |
| --- | --- |
| VA-01 | All key paths are accounted for, including administration, backups, and spares. For a full container copy and two valid factors, every path without the third factor fails, including outside the regular interface. |
| VA-02 | The wrapped data key can only be used through the protected policy. The application process receives neither a data key nor reusable unwrap material. |
| VA-03 | Passphrase, active proof of possession, and fresh biometrics are bound to the same operation. Invalid, missing, expired, and cross-operation evidence keeps the box locked. |
| VA-04 | The approved capture path supports validation of source and method and meets specified PAD, false acceptance, and false rejection criteria. A PIN alone leaves the box locked when biometrics are missing. |
| VA-05 | Locking, cancellation, restart, and expiration terminate authorization. Retry counters and enrollment state retain their meaning across restart and supported restoration. |
| VA-06 | Backups and spares are verified under the complete policy. Migration, device loss, and interruption produce the documented outcome. A former container copy follows its historical unlock policy. |
| VA-07 | Each platform has documented trust boundaries, including plaintext processing, supported platform versions, outputs, and limits under compromise. |

Decisions required before implementation of the respective protection level include qualifying an isolated release component, protected input and identity binding, local verification of the external authenticator, the biometric platform integration, the container format, and the storage and session model. The architecture dependency order begins with a container core supporting the password-or-passphrase profile and verified recovery, followed by qualified hardware-bound profiles and then Red Box once the acceptance conditions are met. Red Box remains a draft until a suitable combination of hardware, platform, and capture path is demonstrated.

## References

- [NIST SP 800-57 Part 1 Rev. 5 – Recommendation for Key Management](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final)
- [RFC 9106 – Argon2 Memory-Hard Function](https://www.rfc-editor.org/rfc/rfc9106.html)
- [RFC 5116 – An Interface and Algorithms for Authenticated Encryption](https://www.rfc-editor.org/rfc/rfc5116.html)
- [NIST SP 800-63B-4 – Authentication and Authenticator Management](https://pages.nist.gov/800-63-4/sp800-63b.html), guidance on authenticators and biometric verification.
- [W3C Web Authentication Level 3](https://www.w3.org/TR/webauthn-3/), particularly User Verification and Authentication Factor Capability.
- [Android Open Source Project – Hardware-backed Keystore](https://source.android.com/docs/security/features/keystore), an example of hardware-protected and authentication-bound key operations.
