# Fully-Encrypted – Red Box biometric vendor inquiries

**27 December 2026 · Drafts ready for submission**

[Deutsche Fassung](../de/Fully-Encrypted-Red-Box-Herstelleranfragen.de.md)

The inquiries are addressed to technical support or product engineering. Use the [RealSenseID contact form](https://realsenseid.com/contact) for the facial authentication product. IriTech provides a [contact form](https://iritech.com/contact-us/). The published [IriTech BK2121U datasheet](https://www.unhcr.org/uk/sites/uk/files/2023-05/2023-itb-046-annex-a2-irishield-bk2121u-lot2_66.pdf) lists `collaboration@iritech.com` for technical support. Only cleared, non-confidential statements and references belong in the public repository.

## Inquiry for RealSense

**Subject – RealSense ID Pro F505/F505L · Evidence of live matching and enrollment state offline**

Hello RealSense team,

Fully-Encrypted is evaluating the RealSense ID Pro F505 (label F505L, F500 module) for an offline release system. A Trusted Application (TA) in OP-TEE on an i.MX 8M Plus makes the release decision. Linux can relay sensor traffic and is outside our trust boundary. Facial verification is one of three factors. The container passphrase and an enrolled YubiKey are also required.

We are evaluating Device Mode with on-device matching. Could you route these questions to your product or firmware security team as needed?

1. **RS-01 · Model and supported configuration.** Which hardware revision, firmware, SDK version, and license or feature package provide offline live matching with enforced presentation attack detection (PAD) on the F505L? What features require external services during provisioning, following reset, or on cold boot?
2. **RS-02 · Evidence of new capture.** The SDK documentation describes a protected session for each request. How can the TA determine that a positive result was produced from a live capture started after its specific request, with PAD active and passed for that run? Can the TA provide a single-use request value or make the association through a documented protected session? What behavior is guaranteed after cancellation, timeout, USB disconnection, and restart?
3. **RS-03 · Binding to the template actually matched.** The public result callback supplies status, user ID, and score. Is a sensor-authenticated reference, generation, or state identifier available for the template or set of templates actually used? If binding relies on immutable enrollment without a result field, how are changes under the same visible ID reliably detected or prevented?
4. **RS-04 · Enforced administration.** Can live matching and management be assigned different privileges? How can faceprint import and export, image-based enrollment and matching, deletion, adaptive changes, PAD configuration, re-pairing, servicing, and reset be blocked or restricted to prior authorization by a designated administrator? Please identify the paths enabled on this SKU, whether the TA can be the protected administrative authority, and the trust relationships invalidated on reset.
5. **RS-05 · Database and firmware rollback.** Product documentation describes firmware rollback and database migration. How can the TA authenticate the actual firmware and enrollment state offline? Is there a protected minimum firmware version or a rollback-protected enrollment identifier? What evidence survives reboot, servicing, migration, or a supported restore of older state?
6. **RS-06 · Test material and trust boundary.** Can you provide a version-specific interface description including result fields, how to establish trust in the device key, requirements for implementation at the protected endpoint, and expected failure behavior? Reproducible test data without real facial features and a PAD report or summary identifying the exact model, firmware, and mode would be helpful. If the available SDK interface requires a trusted host, please state that requirement explicitly.

For each answer, please indicate whether the property is shipping, optional, planned, or unsupported. Include the relevant version, mode, and reference. We can use a vendor-approved acceptance procedure in our lab.

Thank you,  
Fully-Encrypted

## Inquiry for IriTech

**Subject – IriShield-USB BK2121U · Fresh iris matching, enrollment binding, and gallery rollback protection**

Hello IriTech team,

Fully-Encrypted is evaluating the IriShield-USB BK2121U with on-device iris matching and its internal gallery. The unit is intended for offline operation. A Trusted Application (TA) in OP-TEE on an i.MX 8M Plus must be able to verify the result independently of the host application. It authorizes release only in conjunction with the container passphrase and the enrolled YubiKey.

The public IDDK 2000 .NET manual describes matching through `Compare11` and separate signed, encrypted template exports. Please confirm the following for the unit you can supply.

1. **IT-01 · Orderable variant and feature set.** Which model and hardware revision, firmware, IDDK version, license, or option enables on-device 1:1 matching, the internal gallery, and protected result delivery? Are those features available in a currently supported Linux or embedded SDK, and can they run entirely offline after provisioning?
2. **IT-02 · Live capture and PAD.** How does the BK2121U bind a comparison to a new capture started after the TA request? How can the protected verifier distinguish a new capture from a retained result after cancellation, timeout, or restart? Which iris PAD capabilities and verifiable results are available for this model and mode? Is there a report for the exact model and version?
3. **IT-03 · Authenticated match evidence.** Does the sensor produce a signed or otherwise authenticated statement covering a fresh TA request value or protected capture session, PAD outcome, match result, and the gallery entry or template actually used? How does that evidence differ from `GetEncryptedResultTemplate` and `GetEncryptedEnrolleeTemplate` with caller-supplied data? Please specify the fields and steps covered by the device key and whether this requires exporting templates.
4. **IT-04 · Change under the same identifier.** If import adds templates under an existing enrollment ID, what changes in the verifiable enrollment reference? If binding relies on an immutable gallery, which device privileges restrict import, additional enrollment, deletion, certificate changes, servicing, and factory reset? Can changes require prior TA authorization, or are previously valid trust bindings always invalidated when enrollment changes?
5. **IT-05 · Rollback and power failure.** The manual documents loading and committing through `LoadGallery` and `CommitGallery`. What device-protected state distinguishes the current authorized gallery from an older valid gallery? What do the TA and unit observe after power loss before or after `CommitGallery`, a supported restore, factory reset, or firmware change? Is there an authenticated firmware version and an enforceable minimum?
6. **IT-06 · Verifiability.** Can you provide the API and protocol description for the proposed BK2121U configuration, the secure way to obtain the device key, documented administration and recovery procedures, and a vendor-approved laboratory procedure? Result examples using synthetic data that show how capture and enrollment are bound would be helpful. Please identify any trust assumptions about the host or its SDK.

For each answer, please indicate whether the property is shipping, optional, planned, or unsupported. Include the version, mode, and reference. The interface specification and a vendor-approved laboratory procedure would support our next review.

Thank you,  
Fully-Encrypted

## Evaluating responses within the project

For each question, record its status, exact configuration, supporting evidence, test case, and remaining limitation. A product description, user ID, separately signed exports, or general PAD certificate is insufficient evidence of the full release chain. If the vendor provides no authenticated statement for each match, evaluate the vendor-substantiated enforced administration path in the [sensor evidence review](./Fully-Encrypted-Red-Box-Sensor-Evidence.en.md). The [laboratory acceptance plan](./Fully-Encrypted-Red-Box-Biometric-Lab-Plan.en.md) maps the responses to TA decisions. The [open vendor evidence list](./Fully-Encrypted-Red-Box-Open-Vendor-Evidence.en.md) maps both inquiries to the acceptance criteria.

## References

- [RealSenseID contact form](https://realsenseid.com/contact) · [F50x Product Documentation](https://dev.realsenseai.com/wp-content/uploads/2026/09/RealSense_ID_F50X_Product_Documentation.pdf), §§ 5, 6 and 7 · [RealSenseID SDK](https://github.com/realsenseai/RealSenseID/tree/a646592530db31d329334858ef5a022f99e9f2c9).
- [IriTech BK2121U – datasheet with technical contact](https://www.unhcr.org/uk/sites/uk/files/2023-05/2023-itb-046-annex-a2-irishield-bk2121u-lot2_66.pdf) · [IDDK 2000 .NET API Reference Manual, v1.4](https://iritech.com/wp-content/uploads/2022/03/IDDK-2000-API-Reference-Manual-for-.NET_.pdf), §§ 3.4–3.6 and 3.8 · [MOSIP Marketplace BK2121U](https://marketplace.mosip.io/products/200).
