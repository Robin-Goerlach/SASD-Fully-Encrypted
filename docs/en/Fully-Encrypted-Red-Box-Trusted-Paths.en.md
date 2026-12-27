# Fully-Encrypted – Red Box Trusted Paths into OP-TEE

**27 December 2026 · Architecture draft, no hands-on approval**

[Deutsche Fassung](../de/Fully-Encrypted-Red-Box-Vertrauenspfade.de.md)

## 1. Decision and trust boundary

On the i.MX 8M Plus reference platform, Red Box is intended to verify **the passphrase, fresh biometrics, and active proof of possession together in the protected release component**. This document elaborates AR-05 through AR-08 and VA-01 through VA-05 of the [architecture](./Fully-Encrypted-Architecture.en.md). It complements the [offline platform assessment](./Fully-Encrypted-Red-Box-Platforms.en.md) and phases P2 and P3 of the [lab plan](./Fully-Encrypted-Red-Box-Lab-Setup.en.md).

The Red Box Trusted Application (TA) in OP-TEE manages the release operation and enforces the final decision. Linux can handle file and device transport. An ordinary Linux interface, USB drivers, and non-secure shared memory give the TA no trusted statement about input, identity, sensor state, or time. They may carry encrypted or otherwise protected messages. Plaintext passphrases, biometric material, and data keys stay out of this transport surface. An approved peripheral or additional verifier extends the trusted computing base only for explicitly approved devices, firmware, and responsibilities. (GP-1, OP-1)

**EVK priority.** First qualify a separate paired terminal with its own input and trusted display. A user interface under direct OP-TEE control is the second architectural path if the actual platform demonstrably supports its input, display, and isolation chain. The terminal model remains open. The standard Linux keyboard and HDMI interface are suitable for synthetic credentials in preliminary tests. They are unsuitable for Red Box release. The EVK documentation establishes the connectors. It does not establish a complete trusted user interface for this use case. (GP-1, NX-1)

## 2. Protected passphrase entry

| ID | Design requirement |
| --- | --- |
| **TP-01 · Trusted display** | The approved interface shows the expected box, purpose, and entry state using data from the protected box record. A name confirmed at enrollment and a recognizable identifier help the user recognize the intended box. Opening and changing factors must be distinguishable. An indicator controlled by the protected component identifies genuine entry mode. Linux must be unable to substitute or obscure this display. |
| **TP-02 · Direct platform path** | If a native Trusted User Interface (TUI) is qualified, the specific platform must exclusively control the full path during entry. This covers input hardware, display buffers, relevant controllers, and DMA and interrupt paths. Returning control to Linux discards the input state. A successful OP-TEE boot, a graphics console, or the name of a TUI API is insufficient evidence. |
| **TP-03 · Separate terminal as the reference path** | A dedicated device with local confirmation and protected firmware is uniquely bound to the release component at enrollment. It authenticates the TA and displays only operation data confirmed by it. The protected channel terminates at the TA or in an equivalently approved component inside the defined trust boundary. Linux transports at most ciphertext. At initial setup, verify the device identity using already trusted information or protected proof of possession before committing the pairing. A standardized mutually authenticated channel such as TLS 1.3 using a maintained library is an option if both endpoints are demonstrably protected and operation binding is checked separately. Authorization data is sent only after both peers have authenticated, with no early data. (TLS-1) |
| **TP-04 · Entry and verification** | The user enters the passphrase for the current operation after seeing its trusted details. Verification, including key derivation and retry limiting, occurs in the protected component against the authorized box record. The container file, client, and terminal receive no persistently usable substitute for the secret. Entry buffers and derived temporary verification material are cleared within each controlled area after use or cancellation. Input and verification data stay out of plaintext shared memory, clipboards, consoles, diagnostics, and backups. |

The terminal may briefly handle the plaintext passphrase in its own protected environment while the user enters it. This requires a verified device and firmware lifecycle with unambiguous pairing and controlled replacement. A conventional PIN pad is a candidate only if it can demonstrate the necessary passphrase character set, protected display, verifiable peer, and binding to the specific operation. A PIN used to activate the YubiKey is a separate secret and cannot replace the container passphrase.

## 3. Fresh biometric evidence

| ID | Design requirement |
| --- | --- |
| **TP-05 · Enroll sensor and identity** | At enrollment, the TA binds a uniquely identifiable sensor or verifier, approved configuration, allowed modality, and pseudonymous reference to the enrolled person to the box. Device identity must be established through a verified vendor chain or unambiguously verified pairing, for example. A serial number reported by Linux is insufficient. Templates and raw captures stay in the approved biometric processing environment. |
| **TP-06 · Request a fresh measurement** | The TA starts a single-use, short-lived operation for the already validated box, key generation, policy, session, and purpose. It uses this operation to request **a new capture and local match** for the enrolled person. A freshly delivered old match is not fresh biometrics. The protected component generates an unpredictable, single-use identifier for the request and binds it to its active operation. |
| **TP-07 · Establish the result** | Acceptable evidence establishes the identity of the approved verifier, binding to the specific request, a new capture, the expected person and modality, and successful matching and PAD, including required liveness detection. These properties may be carried in authenticated result data or established by a qualified, uniquely associated operation and its protected configuration. A bare success signal or host-supplied configuration field is insufficient. |
| **TP-08 · Verify up to the TA** | The TA accepts authenticated operation-bound evidence or itself terminates an approved authenticated sensor channel with unambiguous request/response binding. An approved biometric verifier can act as an intermediary if its capture path up to the sensor is protected and the TA can verify its identity, configuration, and result binding. A component that merely endorses an unprotected result after the fact fails this requirement. |
| **TP-09 · Binding and expiry** | The TA maintains operation state and deadlines inside the protected trust boundary. Session termination, a TA restart, locking, cancellation, expiry, or loss of the required device channel invalidates pending operations. Old evidence remains unusable after restoration of a container file. Qualify the time source for the target configuration. A host clock, vendor log time, or timestamp in a sensor packet alone cannot substitute for binding to the operation. (GP-2, OP-1) |

PAD addresses presentations in front of the sensor. An authenticated capture path also protects against untrusted or injected results on the way to the TA. Both properties must hold for the specific combination. A local match and encrypted device channel by themselves do not establish that the current request actually initiated a new capture of the intended person under the required mode. (NI-1)

### Lab candidates

| Candidate | Documented capabilities | Evidence still needed for Red Box |
| --- | --- | --- |
| **RealSense ID Pro F505/F505L** | The vendor describes on-device face authentication and anti-spoofing. The SDK documents a paired secure communication mode and a new protected session per request. (RS-1) | For the selected device, firmware, SDK, and license, establish how the TA can match the response to the request, verify the modality actually used and the expected enrollment, and determine whether every permitted success requires a new capture with PAD. The cited material does not establish an API for arbitrary externally signed evidence fields. Qualify the protected channel at its intended protected endpoint. |
| **IriShield-USB BK2121U** | The product listing describes optional on-device iris matching and a PKI security processor. (IR-1) | Provide vendor and acceptance evidence for local 1:1 verification or unambiguous binding to the expected enrollment, PAD, authenticated freshness, and the result format for the actual unit and SDK. |
| **General-purpose RGB or depth camera** | Image source and comparison instrument for the lab. | A release role is possible with a separately qualified protected capture and processing chain. Frames from a normal Linux camera stream and host-side success values cannot authorize the TA. |

## 4. Joint release and lifecycle

**TP-10 · Joint decision.** The TA accepts passphrase verification only from its own protected procedure, verifies fresh proof from the enrolled external authenticator with active confirmation, and verifies biometric evidence for the current request. The release component may accept factors in a qualified order. They count jointly only if they belong to the same box, generation, release policy, purpose, and session, and are still valid. The final check and one-time consumption form a consistent decision. Concurrent requests can cause a release to take effect only once. The application receives session-bound data access. The unwrapped data key stays inside the protected boundary.

**TP-11 · Enrollment, failure, and replacement.** Changes to the terminal, sensor, or enrollment require an explicitly displayed administrative operation under the previous complete release policy. A pre-enrolled equivalent spare may take over the relevant path. Device failure or uncertainty about authenticity, the time source, configuration, or the resulting protection keeps the box locked. While offline, the TA can assess only previously provisioned trust data and approved versions. Handling stale trust data and changes after firmware updates belongs to platform qualification.

## 5. Lab evidence

| ID | Test | Expected outcome |
| --- | --- | --- |
| **QE-01** | Document and check the trusted display/input path with a synthetic secret. Consider host-generated prompts, errors, logs, and shared memory at their respective trust boundaries. | Release accepts input only from the enrolled path. The normal environment receives neither the passphrase nor reusable verification values. The trusted display clearly identifies the box and purpose. |
| **QE-02** | Genuine approved input and fresh capture in the approved mode. Compare with a missing factor, a wrong sensor, or a different enrolled person. | Only a complete operation with the expected enrollment releases access. |
| **QE-03** | Positive and negative lab findings for photo and video presentations or appropriate iris test fixtures, PAD, and binding the evidence to a new capture. | A local match without complete evidence keeps the box locked. Matching, PAD, and path authenticity are evaluated separately. |
| **QE-04** | Evidence from another operation, a past time window, or an already consumed release as controlled negative cases. Include restart, interruption, and concurrent requests. | Only the current, one-time, complete release takes effect. Expired and cancelled sessions stay locked. |
| **QE-05** | Cold start without network connectivity and restoration with a qualified spare. Replace or update the sensor or terminal under the permitted lab procedure. | The intended configuration opens under the complete policy only. Missing trust evidence blocks release. |
| **QE-06** | Termination of authorization and review of controlled storage locations with synthetic test data. | Access ends with the session. Passphrases, raw captures, templates, and reusable evidence stay out of ordinary logs and backups. |

These checks supplement lab cases LB-03 through LB-07. Record open-bench results and vendor statements separately from findings on an approved configuration. Selection of the terminal, protected endpoint integration, the exact sensor evidence contract, and qualification of the time source remain open. A missing item leaves the combination without Red Box release evidence.

## References

- **GP-1** [GlobalPlatform · TEE System Architecture](https://globalplatform.org/specs-library/tee-system-architecture/) · [Trusted User Interface PP-Module](https://globalplatform.org/specs-library/trusted-user-interface-pp-module-v1-0-gpt_spe_142/)
- **GP-2** [GlobalPlatform · TEE Internal Core API Specification](https://globalplatform.org/specs-library/tee-internal-core-api-specification/)
- **OP-1** [OP-TEE · Core and shared memory](https://optee.readthedocs.io/en/latest/architecture/core.html#shared-memory) · [Trusted Applications](https://optee.readthedocs.io/en/latest/architecture/trusted_applications.html) · [Secure storage](https://optee.readthedocs.io/en/latest/architecture/secure_storage.html)
- **NX-1** [NXP · i.MX 8M Plus EVK Quick Start Guide](https://www.nxp.com/docs/en/quick-reference-guide/8MPLUSEVKQSG.pdf)
- **RS-1** [RealSense · ID Pro F50x product documentation](https://dev.realsenseai.com/wp-content/uploads/2026/09/RealSense_ID_F50X_Product_Documentation.pdf) · [RealSenseID SDK, Device Mode and Secure Communication](https://github.com/realsenseai/RealSenseID/blob/master/Readme.md)
- **IR-1** [MOSIP Marketplace · IriShield-USB BK2121U](https://marketplace.mosip.io/products/200)
- **NI-1** [NIST SP 800-63B-4 · Authentication and Authenticator Management](https://pages.nist.gov/800-63-4/sp800-63b.html) · [ISO/IEC 30107-3:2023 · Biometric presentation attack detection testing and reporting](https://www.iso.org/standard/79520.html)
- **TLS-1** [RFC 8446 · TLS 1.3, including 0-RTT replay considerations](https://www.rfc-editor.org/rfc/rfc8446.html#section-8)
