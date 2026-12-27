# Fully-Encrypted – Protection Levels and Red Box

**27 December 2026 · Reviewed requirements draft**

## 1. Scope

These requirements apply to locally decryptable container files and their encrypted backups. The user selects an unlock policy for each container at encryption time. It applies to every supported way of opening or restoring the container. This draft specifically considers a copy of the locked container that may be available outside the original application. Once a container is open, the system processing it is part of the trust boundary. File size, timestamps, and other external metadata may be visible depending on the format.

## 2. Selectable protection levels

| Protection level | Required to open | Use and consequences |
| --- | --- | --- |
| Password or passphrase | The chosen container secret. | Works on supported devices without enrolled hardware. For a stolen copy, protection depends heavily on the strength of the secret and password-based key derivation. |
| Hardware-bound | Container passphrase and an enrolled hardware authenticator. | Suitable when the user wants a possession factor or chooses to exclude biometrics for accessibility or availability reasons. |
| Hardware-bound with biometrics | Container passphrase, an enrolled hardware authenticator, and a fresh iris or facial verification using an approved method. | If selected at setup, biometrics become mandatory for that container. |
| Red Box | Container passphrase, an enrolled **external** hardware authenticator, and a fresh iris or facial verification subject to the mandatory checks in section 4. | Highest protection level. Availability depends on acceptance testing for the particular hardware and platform combination. |

**Nesting** is an additional option. The initial scope is one outer container with one or more sibling inner containers. Each layer has an independent data key and its own unlock policy. An inner container stays locked after the outer one is opened. If both layers use a passphrase, they must use different ones. An inner Red Box must satisfy its own three factor checks. Multiple passphrases still count as the same type of factor, knowledge.

## 3. Common requirements

| ID | Requirement |
| --- | --- |
| FE-01 | Before encryption, Fully-Encrypted displays the required factors, device dependencies, and consequences of loss. The user explicitly confirms the selection. |
| FE-02 | Protected data uses authenticated encryption. Key derivation and encryption use established methods from maintained libraries. Argon2id as specified in RFC 9106 is a candidate for password-based key derivation. The architecture design will specify the format, parameters, and libraries. |
| FE-03 | Whenever biometrics are required, the user must also enter the container passphrase at every unlock. This applies when switching from iris to facial recognition and when restoring from a backup. A system sign-in or device PIN cannot substitute for the container passphrase. |
| FE-04 | The selected unlock policy is cryptographically bound to the container, key material, and format version. Tampered or unsupported policies keep the container locked. Every available path to the data key must satisfy the selected policy. |
| FE-05 | Changing the protection level or permitted factors requires full authorization under the existing policy. A security-sensitive migration must use a new independent data key and re-encrypt the data consistently whenever a former unlock path could still recover the existing data key. Historical copies and backups remain subject to the policy in force when they were created and require separate migration where appropriate. |

## 4. Mandatory Red Box checks

All the following requirements are mandatory. The three factors are checked for the same container and the same current unlock operation.

| ID | Mandatory check | Release condition |
| --- | --- | --- |
| RB-01 | Knowledge | The user enters the container passphrase for the current operation. The passphrase is required to release the data key. |
| RB-02 | Possession and intent | An enrolled external hardware authenticator uses a non-exportable key. The user actively confirms the operation on the authenticator. Connecting the device alone is insufficient. |
| RB-03 | Biometrics | A fresh iris or facial verification uses an enrolled method that has passed acceptance testing on the platform. Release requires a match against an approved biometric enrollment and successful presentation attack detection (PAD), including liveness detection. Changes to the enrolled identity require full authorization under the existing policy. |
| RB-04 | Trusted capture | The key release component must be able to verify the origin, integrity, and freshness of the biometric result. The platform must reliably enforce or attest to the biometric method that was actually used. A generic signal such as WebAuthn User Verification is insufficient because a PIN can satisfy it. A webcam is eligible once its particular combination of sensor, software, and platform has passed acceptance testing. |
| RB-05 | Binding to the unlock operation | Hardware and biometric evidence each apply to a single operation for the intended container. Replayed, expired, foreign, or cross-session evidence keeps the container locked. |
| RB-06 | Joint key release | A protected mechanism releases the necessary key material only after all three factors pass. This applies to copied files outside the normal interface and to every backup. A token that only produces a sign-in assertion or an application that merely reads a local verification result does not by itself establish this property. |
| RB-07 | Failure behavior | Missing factors, inconclusive results, unapproved sensors, or failed integrity checks keep the container locked. The responsible protected component limits failed attempts. Opening the container again after locking requires a fresh unlock operation. |
| RB-08 | Biometric data | Matching takes place locally in a protected component. Fully-Encrypted keeps raw captures and biometric templates out of containers, backups, and logs. The application receives only the evidence needed for authorization. |

## 5. Loss and replacement

At setup, the user may enroll a spare authenticator and a second approved biometric method. The app must offer to test the spare path under the full Red Box policy before setup is complete. Any one enrolled hardware authenticator and one enrolled biometric method are sufficient for their respective factors. The container passphrase is always required as well. Later replacement requires full authorization under the existing policy.

If the passphrase is lost or any one of the three factor types becomes permanently unavailable, the contents remain locked. This also applies when restoring a backup. Spare devices improve availability. A backup contains only encrypted data and follows the unlock policy for that version.

## 6. Acceptance before Red Box release

| ID | Check | Expected outcome |
| --- | --- | --- |
| AC-01 | Correct passphrase, enrolled hardware, and fresh approved biometrics. | The intended container opens. An enrolled spare path passes the same check. |
| AC-02 | Each factor in turn is missing or incorrect. Include an unregistered authenticator and a platform verification that used only a PIN. | The container stays locked. |
| AC-03 | Present a printed photo, a photo on a screen, or a playing video to facial recognition. Use test presentations relevant to the approved iris system. | Authorization is denied. |
| AC-04 | Use an unapproved sensor, an untrusted image source, or evidence that belongs to a different operation. | Authorization is denied. |
| AC-05 | Use a container copy and a restored backup, each with all factors and with each factor omitted in turn. | Access requires the complete policy for that version, including outside the normal application interface. |
| AC-06 | Modify data or authorization metadata, disconnect the camera, cancel an unlock operation, or attempt a policy change without full authorization under the existing policy. | The container remains locked or the change is discarded. |
| AC-07 | Open the outer container and access a locked inner container. | The inner container still requires its own full authorization. |
| AC-08 | Change the protection level or replace an authenticator with an old backup available and interrupt the migration. | The new version follows the new policy. The old version follows its previous policy. An interruption leaves a consistent, recoverable version. |

Individual photo and video tests are minimum checks. Before release, each supported combination requires a predefined test plan covering false accepts, false rejects, and PAD effectiveness. Record the sensor, software version, platform, test scope, and results. The hardware selection, protected key release mechanism, acceptance thresholds, and container format remain open. Red Box is eligible for release after the requirements have been demonstrated.

## References

- [Fully-Encrypted – Encryption Software Reference Study](https://github.com/Robin-Goerlach/Fully-Encrypted/blob/32609d9d0e65e9518a0eb0f37756f8d78cd12496/docs/en/ENCRYPTION-SOFTWARE-REFERENCE.md), especially the sections on threat modeling, recovery, and alternate key release paths.
- [NIST SP 800-63B-4 – Use of Biometrics](https://pages.nist.gov/800-63-4/sp800-63b.html#biometrics), guidance on biometric performance, PAD, and authenticators. NIST covers network authentication and requires a non-biometric option in that context. Red Box defines a local container policy with mandatory biometrics and makes no NIST AAL claim.
- [W3C Web Authentication Level 3 – Authentication Factor Capability](https://www.w3.org/TR/webauthn-3/#sctn-authentication-factor-capability), on the different meanings of User Verification.
- [RFC 9106 – Argon2 Memory-Hard Function](https://www.rfc-editor.org/rfc/rfc9106.html), the reference for the password-based key derivation candidate.
