# Fully-Encrypted – Red Box biometric laboratory acceptance plan

**27 December 2026 · Planned, execution pending**

[Deutsche Fassung](../de/Fully-Encrypted-Red-Box-Biometrie-Laborpruefplan.de.md)

## 1. Objective and setup

The Trusted Application (TA) must be able to establish that a **new PAD-checked capture** belongs to the open request, that the matcher used the **currently authorized enrollment**, and that older device or enrollment states cannot restore revoked authorization. PAD means presentation attack detection at capture. This plan specifies SE-01 through SE-05 from the [sensor evidence review](./Fully-Encrypted-Red-Box-Sensor-Evidence.en.md). The [vendor inquiries](./Fully-Encrypted-Red-Box-Vendor-Inquiries.en.md) request the outstanding prerequisite evidence.

| Component | Laboratory setup |
| --- | --- |
| Release component | i.MX 8M Plus EVK with OP-TEE and the intended TA. Record the TA build, actual storage backend, and provisioning state. Where the product path uses eMMC RPMB, demonstrate the property with genuinely provisioned RPMB. |
| Sensor | Separate qualification record per variant. RealSense F505/F505L in qualified Device Mode or IriShield BK2121U with on-device 1:1 matching and internal gallery enabled. Record hardware revision, firmware, SDK, license or feature package, administration paths, transport, and PAD mode. Use one sensor path per run. |
| Additional factors | Add the STM32U5G9J-DK2 and enrolled lab YubiKey only in the integrated setup described in the [STM32 lab setup](./Fully-Encrypted-Red-Box-STM32-Lab-Setup.en.md). The PoC produces a TA decision for a test object containing no production data. |
| Test states | One valid enrollment **E1** and fully authorized replacement **E2** under the same visible lab ID. Revoke E1 when the change is committed. **F1** and **F2** are approved lab firmware states, with F2 as the new minimum after an authorized update. Numbers label test states. Use willing lab participants for genuine live runs and documented synthetic vendor data for state and result cases. |
| Observations | The protected endpoint finding and the TA decision for the specific operation are authoritative. A viewer display or host SDK callback can assist diagnosis. Test the later integrated path with networking disabled. |

Before device acceptance, the vendor or interface specification must identify the trust anchor, the meaning of the result, and the trust boundary of the selected mode. The [enrollment protection assessment](./Fully-Encrypted-Red-Box-OP-TEE-TLS-and-Biometric-Protection.en.md) defines two qualifying paths. **Path A** supplies an authenticated statement covering fresh capture, PAD, match, and the enrollment state actually used. **Path B** binds a fresh match to a uniquely authorized enrollment through demonstrated, enforced sensor administration. On Path B, all relevant management paths must enforce prior TA authorization or reliably invalidate the existing trust binding on change. Path B also requires evidence of fresh PAD-checked capture for the operation.

## 2. Test sequence

1. **Baseline before changes.** Record a valid live run with the documented configuration and E1. For Path A, record the enrollment reference authenticated by the device. For Path B, document the enforced administration restrictions and unique binding. Set the validity window and expected cancellation, disconnect, and restart behavior before execution.
2. **Recheck after each change.** For state changes, fully authorize E2, revoke E1, and demonstrate E2 as a positive control before the negative tests. Start repeat runs from a verified baseline. Preserve the newer protected reference state throughout each rollback case.
3. **Test material and limitations.** Functional checks can first use vendor-approved synthetic results or state fixtures to evaluate the decision logic. Hardware runs use documented administration, reset, and restore paths on lab units. If a supported procedure is unavailable, the hardware result remains open unless equivalent, reviewed vendor evidence covers the case. Carry out destructive cases on dedicated, expendable lab units.
4. **Order and repetition.** Run each applicable case three times per qualified configuration. For persistence cases, begin each repetition with a cold boot from the intended state. This is a repeatability requirement for functional acceptance. Statistical PAD performance requires a separate evaluation, for example under ISO/IEC 30107-3.

### Fresh capture and PAD

| Case | Controlled procedure | Expected protected-path result |
| --- | --- | --- |
| **BL-F01** | Start a new TA request and then perform live capture in the approved mode against the current enrollment. | PAD and match are associated with the same open request. The TA accepts the biometric factor for that operation only. |
| **BL-F02** | Start two requests in succession. Use the vendor test cases for a past success and an earlier capture in separate runs. Begin the second operation without a new eligible capture. | Neither the old result nor a new response about an old capture satisfies the second request. A newly started eligible capture can satisfy a subsequent operation. |
| **BL-F03** | Run separate cases for cancellation, operation expiration, USB disconnect, and TA restart before the result arrives. Use vendor cases for late results. | The previous operation remains invalid. Continuation requires a new request and fresh capture. |
| **BL-F04** | Use approved cases for absent or unconfirmed PAD. For face, include an approved photograph test and verify that a separate SDK result from image-file mode cannot satisfy the live path. For iris, use the vendor's PAD materials for the exact mode. | Only the verified live mode with passing PAD counts. An image quality score, a match, or a result from another mode alone is insufficient. |

### Enrollment binding and administration

| Case | Controlled procedure | Expected protected-path result |
| --- | --- | --- |
| **BL-B01** | Use vendor material with the same visible ID and a different template or template set. For Path B, evaluate a documented management operation without the required authorization through the intended administration mode. | The TA rejects the different authenticated reference or enforced administration keeps the bound enrollment unchanged. An unchanged displayed ID is diagnostic information. |
| **BL-B02** | Authorize E1 → E2 under the complete existing policy. Separately evaluate absent authorization, an omitted existing factor, and presenting the new biometric alone. The administration matrix covers imports, additions, deletion, adaptation, servicing, and re-pairing. | Only a complete change under the existing policy establishes E2. The reference or protected binding changes verifiably. E1 stays revoked. |
| **BL-B03** | Evaluate a documented factory reset and replacement with a second lab device in separate cases. The old visible lab ID may be reused in the test environment. | The old device and enrollment binding cannot authorize release. Only the intended authorized replacement process can establish a new binding. |

### Rollback and integrated decision

| Case | Controlled procedure | Expected protected-path result |
| --- | --- | --- |
| **BL-R01** | With E2 valid, assess the older E1 sensor state through documented restoration or an approved vendor fixture. The TA still expects E2. | Sensor restoration cannot reauthorize E1. The old state is rejected, invalidates the binding, or is demonstrably prevented by the sensor. |
| **BL-R02** | After E2, evaluate an older TA or container backup. Record TA state, container backup, and combined restoration with older sensor state as separate cases. Record the protected minimum and revocation state and the sequence of observed decisions. | E1 remains revoked in all cases. Release stays locked when the state cannot be unambiguously validated. Evidence must cover older state that still appears valid. |
| **BL-R03** | Evaluate controlled power loss at documented boundaries of the authorized transition. Record separate runs before the change starts, between sensor and TA confirmation, and after successful completion. For IriShield, include documented persistence behavior around `CommitGallery`. | After cold boot, only a fully consistent, still-authorized state can be used. An intermediate state remains locked. After revocation is committed, E1 is never accepted after restart. |
| **BL-R04** | After authorized update to F2, check the approved new version as a positive control. Evaluate an older, formerly valid F1 version separately using the vendor procedure or qualified test material. | Only authenticated, approved firmware can participate in release. The new minimum remains enforced after reboot. For RealSense, the test includes the documented downgrade case where the exact procedure is available. |
| **BL-I01** | Cold boot the integrated setup offline. Run the positive case with all three valid factors in one operation. Separately omit each factor and test valid factors belonging to different operations. | Only the single fully valid operation can trigger lab release. Host display, sensor success, and token status remain individual observations. |
| **BL-I02** | Repeat a positive run using the current enrollment after the planned negative cases and any necessary authorized recovery. | The intended recovery restores normal lab release under the same three mandatory checks. Revoked states remain locked out. |

## 3. Acceptance and reporting

| Sensor review criterion | Cases | Prerequisite evidence requested from vendors |
| --- | --- | --- |
| **SE-01 · Freshness and origin** | BL-F01 through BL-F04 | RS-02, RS-06 · IT-02, IT-03, IT-06 |
| **SE-02 · Enrollment actually used** | BL-B01, BL-B02 | RS-03 · IT-03, IT-04 |
| **SE-03 · Enrollment administration** | BL-B02, BL-B03 | RS-04 · IT-04 |
| **SE-04 · Rollback and interruption** | BL-R01 through BL-R04 | RS-05, RS-06 · IT-05, IT-06 |
| **SE-05 · Full offline policy** | BL-I01, BL-I02 | RS-01, RS-06 · IT-01, IT-06 |

For each run, record the date, case ID, device alias, build and configuration, evidence path, before and after state, pseudonymous operation and enrollment references, capture and TA decision timing in auditable order, outcome, and any deviation. Logs, screenshots, and reports exclude raw images, biometric templates, passphrases, key material, and confidential vendor documentation.

- **Pass** means the expected sensor behavior and TA decision were demonstrated for the specified configuration. Product approval requires evidence from the real protected path.
- **Fail** means an expected observation was absent or the TA released an invalid operation. Any invalid release blocks product approval of the configuration.
- **Open** means prerequisites, a supported procedure, or equivalent verified evidence are missing. Record simulated results as such. They do not establish sensor approval on their own.

Reevaluate affected findings after changes to firmware, SDK, PAD, or administration. Face and iris qualify separately. Switching modalities remains subject to the previously authorized policy.

## References

- [NIST SP 800-63B-4 · Use of biometrics and sensor integrity](https://pages.nist.gov/800-63-4/sp800-63b.html#use-of-biometrics).
- [ISO/IEC 30107-3:2023 · Presentation attack detection testing and reporting](https://www.iso.org/standard/79520.html).
- [OP-TEE · Secure storage and RPMB](https://optee.readthedocs.io/en/latest/architecture/secure_storage.html).
