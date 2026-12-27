# Fully-Encrypted – Open Red Box vendor evidence

**28 December 2026**

[Deutsche Fassung](../de/Fully-Encrypted-Red-Box-Offene-Herstellernachweise.de.md)

The release chain remains unverified on the intended hardware for both **RealSense ID Pro F505/F505L** and **IriShield-USB BK2121U**. This list follows the [sensor evidence review](./Fully-Encrypted-Red-Box-Sensor-Evidence.en.md) and maps the [vendor inquiries](./Fully-Encrypted-Red-Box-Vendor-Inquiries.en.md) to the [laboratory acceptance plan](./Fully-Encrypted-Red-Box-Biometric-Lab-Plan.en.md).

## Evidence required from both vendors

| Evidence | RealSenseID · F505/F505L | IriTech · BK2121U | Lab acceptance |
| --- | --- | --- | --- |
| **SE-01 · Fresh capture and PAD** | **RS-02, RS-06.** Establish the order of TA request, new capture, enforced presentation attack detection (PAD), and matching in Device Mode. The protected-session documentation needs a verifiable statement about the origin and age of the capture actually used. | **IT-02, IT-03, IT-06.** Establish that the exact iris mode starts a new capture and provides an enforced, device-authenticated PAD result. Distinguish the match evidence from separately signed exports and explain what happens with an earlier retained capture, cancellation, or restart. | BL-F01 through BL-F04 |
| **SE-02 · Enrollment actually used** | **RS-03.** Document an authenticated enrollment or template reference for the match, or an enforced and verifiable administration path. Explain what happens when the same visible ID is reenrolled. | **IT-03, IT-04.** Bind the template or set actually compared to the match, or establish an unambiguously bound gallery with enforced administration. The documented `Compare11` distance and separate exports leave this association open. | BL-B01, BL-B02 |
| **SE-03 · Administration and changes in trust** | **RS-04.** Exact privileges for live and image-file modes, import and export, deletion, adaptation, PAD settings, pairing, servicing, and reset. Show which paths enforce prior TA authorization and when an existing binding becomes invalid. | **IT-04.** Roles and permissions for adding templates under the same ID, import, deletion, certificate changes, servicing, and reset. Show how the TA protects the previously authorized enrollment and reliably detects changes in trust. | BL-B02, BL-B03 |
| **SE-04 · Rollback resistance and consistency** | **RS-05, RS-06.** Establish authenticated firmware version, an enforceable minimum version, and protected enrollment state. Explain behavior during the documented firmware downgrade, older database restoration, migration, recovery, and power loss. | **IT-05, IT-06.** Distinguish an older valid gallery from the current one, including cold boot, recovery, and loss of power around `CommitGallery`. Establish authenticated firmware version and an enforceable minimum. | BL-R01 through BL-R04 |
| **SE-05 · Configuration and offline operation** | **RS-01, RS-06.** Specify the orderable revision, firmware, SDK, and license or feature package for PAD and live matching. Provide the interface specification, trust anchor, and any services needed during provisioning, reset, and cold boot. | **IT-01, IT-06.** Specify the orderable variant, firmware, supported Linux or embedded IDDK, and licensing for on-device 1:1 matching and the internal gallery. Document device key provisioning, the trust boundary, and lifecycle dependencies. | BL-I01, BL-I02 |

Both devices require version-specific interface evidence, suitable synthetic examples, and a PAD report scoped to the exact model and mode. For each reply, record the question ID, status (**established**, **partially established**, **open**, or **unsupported**), exact configuration, and source. Record lab findings separately. Keep vendor information without permission for publication outside the public repository.

The selected sensor must support a complete chain. Evidence may come from an authenticated statement for each match or from enforced administration with fresh PAD-checked capture. In either case, the local release path must detect revoked states or reliably prevent their reuse. The TA decision for the current operation governs release. The **container passphrase, enrolled YubiKey, and fresh, approved biometric match** are all required.

## Implementation dependencies

| Work | Prerequisite |
| --- | --- |
| **First offline pairing PoC** | Vendor responses are not a prerequisite. Once the project authorizes implementation, it can start with test data. The first technical check covers maintained TLS 1.3 builds on STM32U5 and in the OP-TEE TA, the matching NXP TA devkit, and local lab identities. The [pairing PoC plan](./Fully-Encrypted-Red-Box-Offline-Pairing-PoC.en.md) defines the narrow STM32-to-TA run. |
| **Laboratory sensor integration** | Identify the model, firmware, SDK, mode, and protected result interface for the selected modality. Device-specific integration follows the evidence path the vendor can substantiate. |
| **Red Box release with real biometrics** | Demonstrate SE-01 through SE-05 on the intended protected path and complete the matching lab cases for the selected sensor. Passing the pairing PoC does not establish biometric acceptance. |

RealSense now directs inquiries about the facial authentication product to **RealSenseID**. The links below identify the contact paths for both product lines.

## References

- [RealSenseID contact](https://realsenseid.com/contact) · [RealSense contact page, which directs facial authentication inquiries to RealSenseID](https://www.realsenseai.com/contact/) · [F50x product documentation](https://dev.realsenseai.com/wp-content/uploads/2026/09/RealSense_ID_F50X_Product_Documentation.pdf).
- [IriTech contact](https://iritech.com/contact-us/) · [BK2121U datasheet with technical contact](https://www.unhcr.org/uk/sites/uk/files/2023-05/2023-itb-046-annex-a2-irishield-bk2121u-lot2_66.pdf) · [IDDK 2000 .NET reference](https://iritech.com/wp-content/uploads/2022/03/IDDK-2000-API-Reference-Manual-for-.NET_.pdf).
