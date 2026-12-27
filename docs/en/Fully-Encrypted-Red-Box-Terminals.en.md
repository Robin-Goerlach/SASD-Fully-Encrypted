# Fully-Encrypted – Red Box Input Terminals

**27 December 2026 · Documentation assessment and interface concept**

[Deutsche Fassung](../de/Fully-Encrypted-Red-Box-Bedieneinheiten.de.md)

## 1. Conclusion

**The STM32U5G9J-DK2 is the first candidate for a lab setup.** The board has a 5-inch, 800 × 480 capacitive touchscreen for evaluating longer passphrases without a separate display. The **NXP MIMXRT700-EVK with RK055MHD091A0-CTG** is the second candidate. NXP documents a hardware trust anchor and DICE-based device attestation for the RT700. Whether the actual setup can bind this evidence to the approved terminal firmware and its channel key is a key acceptance question. (ST-1, ST-2, NX-1)

None of the devices examined has a documented **complete, ready-to-use Red Box connection into OP-TEE**. The two development boards could host a purpose-built, qualified terminal. Commercial devices demonstrate individual parts of the concept. Their documented interfaces do not establish the entire Fully-Encrypted path.

The terminal provides **protected display, entry, and local confirmation** of the container passphrase. The OP-TEE Trusted Application (TA) on the i.MX 8M Plus still enforces the three mandatory checks. The **separate YubiKey** remains the possession factor and **fresh iris or facial verification** remains the biometric factor. A paired terminal is part of the input path. Its device key cannot replace any of those factors. The requirements are in [Trusted Paths into OP-TEE](./Fully-Encrypted-Red-Box-Trusted-Paths.en.md), particularly TP-01 through TP-04, and the [lab plan](./Fully-Encrypted-Red-Box-Lab-Setup.en.md).

## 2. Specific candidates

| ID and model | What the documentation establishes | Red Box assessment |
| --- | --- | --- |
| **BE-01 · ST STM32U5G9J-DK2** | Cortex-M33 with TrustZone, integrated 5-inch capacitive display, USB device interface, and a separate development and debug path. STM32CubeU5 describes security building blocks for boot, updates, and isolation. (ST-1, ST-2) | **First integration candidate.** Approval needs hands-on evidence of control over touch, display, display memory, and a trusted indicator, verifiable firmware state, and a device-bound non-exportable channel key. A board running standard demo firmware with open debug is a lab device for synthetic entry. |
| **BE-02 · NXP MIMXRT700-EVK + RK055MHD091A0-CTG** | MCUXpresso documents this 5.5-inch MIPI panel as supported on the EVK and describes USB configurations. NXP documents EdgeLock Secure Enclave, secure boot, secure debug, and DICE device attestation for the RT700. (NX-1) | **Second integration candidate.** Useful for investigating device identity and firmware binding. Qualify the exact attestation profile, locally verifiable offline evidence for the firmware and channel key, and protected I/O on the actual board. |
| **BE-03 · Ledger Flex** | The vendor describes a Secure Element-driven touchscreen and USB-C. Its developer portal documents a device app model and review process. (LX-1) | **Protected display reference.** No documented Fully-Encrypted app and approval path establishes entry of arbitrary container passphrases, paired peer identity, and a protected device-to-OP-TEE-TA channel. A Secure Element alone does not qualify this path. |
| **BE-04 · Trezor Safe 5** | The vendor describes entering a wallet passphrase on the device for a wallet operation. (TR-1) | **Interaction reference.** The documented wallet passphrase belongs to a different product flow. There is no established general-purpose mode for a Fully-Encrypted passphrase with authenticated, operation-bound transfer to our TA. |
| **BE-05 · REINER SCT cyberJack RFID komfort USB-C** | The vendor documents protected PIN entry for smart cards and on-device prompts, including identifying the requesting party during eID use. (RE-1) | **Separate display and confirmation reference.** The documented entry path serves card PIN and eID operations. Arbitrary container passphrases, box display, and a locally paired OP-TEE endpoint are not established. |

A regular keyboard on the Linux host and its HDMI interface remain useful for preliminary tests. A native TUI on the i.MX 8M Plus is a separate architectural path. It could qualify if the actual platform configuration can exclusively control input, display, relevant controllers, and display memory within the required protected boundary. TUI documentation and processor TrustZone support do not establish that configuration. (GP-1, OP-1)

## 3. Trusted connection to OP-TEE

| ID | What the terminal must demonstrate |
| --- | --- |
| **BT-01 · Local interaction boundary** | The approved device configuration handles touch and presentation. The host receives neither plaintext key events nor an exportable passphrase. Assessment covers display, display memory, relevant buses and DMA, diagnostics, and firmware updates. A dedicated terminal-controlled state indicates genuine protected entry. A normal USB activity LED cannot serve this purpose. |
| **BT-02 · Mutual device binding** | The terminal identifies the enrolled Red Box release component. The TA identifies the enrolled terminal and its designated channel key and verifies its approved device state. A USB identifier, Linux-reported serial number, or possession of an unverified certificate is insufficient. Enrollment and replacement follow the protected administrative operation. |
| **BT-03 · Protected channel** | The lab reference is a wired local link, initially a documented USB data path with reliable transport. A standardized mutually authenticated connection such as TLS 1.3 is acceptable only if its endpoints lie inside the terminal and the TA or an explicitly approved protected component. Linux relays only protected data. Authorization data is sent after mutual authentication completes, without early data. (OP-1, TLS-1) |
| **BT-04 · Trusted operation** | The TA supplies the authenticated box reference, purpose, and current operation details. The display presents those details from the protected path. Boxes with the same name require a distinguishing reference confirmed at enrollment. Input is transmitted and accepted only for that operation. Cancellation, expiry, disconnection, and restart require fresh confirmation. |
| **BT-05 · Offline operation and lifecycle** | An enrolled combination must unlock without a network. Boot and firmware trust, mutual identities, and approval data must be verifiable locally. Replacement and updates are requalified under the previous complete release policy. Development mode, debug access, or removed pairing must block the release profile. |

For the **first setup**, the STM32 is a separate unit next to the existing i.MX 8M Plus EVK. The YubiKey and sensor retain their own paths. If a powered USB data hub is needed, record direct and hub attachment as separate topologies. Verify USB roles and the user data port for the actual board revision. Firmware and device identity evidence, protected display control, and the TA endpoint determine suitability. If the ST setup cannot establish a dependable path, evaluate the RT700 against the same criteria.

## 4. Interface concept

![Concept of a separate Red Box terminal with a trusted display, masked passphrase and on-screen keyboard](../assets/red-box-passphrase-concept.png)

**Concept art for the passphrase step.** “Projektarchiv” is an example name. Proportions, key placement, and the display illustration are not a measured layout for either board. The lamp represents an indicator controlled by the protected terminal. The “Protected entry” state provides a text cue as well. The six bullets are placeholders for masked input. The image uses German labels. The proposed English copy is below.

| German copy | English copy | Purpose |
| --- | --- | --- |
| Geschützte Eingabe | Protected entry | Displayed only after successful validation of the protected input path. |
| Projektarchiv öffnen | Open Project Archive | Example entry. The actual text shows the confirmed box name and, where needed, its reference. |
| Container-Passphrase | Container passphrase | Masked local entry field. |
| Weiter | Continue | Submits input for the current operation. YubiKey and fresh biometrics are still required. |
| Abbrechen | Cancel | Discards input and the pending operation. |

Keyboard qualification covers longer input, spaces, case, deletion, supported special characters, and visible layout changes. The exact character profile must be assigned consistently to enrollment and unlock before implementation. Avoid silent truncation, removal of spaces, or unexpected changes to text. The concept does not import content from the host clipboard.

## 5. Evidence for the next lab run

| ID | Expected evidence |
| --- | --- |
| **BT-A** | Assess a complete synthetic passphrase entry on the actual display size. The selected box, purpose, entry state, and local cancellation remain clear. Include longer input and characters from the intended German and English layout layers. |
| **BT-B** | Use the board revision and firmware record to document protection of the touch path, display memory, state indicator, and device key. A test configuration without that evidence is an interaction trial. |
| **BT-C** | Verify both endpoint identities. An unenrolled device or unapproved firmware keeps the box locked. Diagnostics on the untrusted side show no plaintext entry or reusable release values. |
| **BT-D** | After a disconnected cold start, enter a synthetic secret for the intended box. A different box, mismatched purpose, cancellation, timeout, and lost connection fail safely. |
| **BT-E** | Verify documented terminal replacement under the previous complete policy. Count a positive run as Red Box evidence only if the same operation also verifies the enrolled YubiKey and fresh biometrics. |

The assessment is based on vendor and platform documentation. Physical setup, firmware integration, and hands-on acceptance remain open.

## References

- **ST-1** [STMicroelectronics · STM32U5G9J-DK2 Discovery kit](https://www.st.com/en/evaluation-tools/stm32u5g9j-dk2.html) · [UM3223 hardware manual](https://www.st.com/resource/en/user_manual/um3223-discovery-kit-with-stm32u5g9zj-mcu-stmicroelectronics.pdf)
- **ST-2** [STMicroelectronics · STM32CubeU5 security reference software](https://www.st.com/en/embedded-software/stm32cubeu5.html) · [AN5347 · Arm TrustZone on STM32](https://www.st.com/content/st_com/en/technical-documents/an5347-introduction-to-arm-trustzone-features-on-stm32l5-stm32u5-and-stm32u3-mcus-stmicroelectronics_asset/chunk-001-topic-an5347-trustzone.html)
- **NX-1** [NXP · i.MX RT700 and EdgeLock capabilities](https://www.nxp.com/products/i.MX-RT700) · [MCUXpresso · i.MX RT700 EVK display and USB configurations](https://mcuxpresso.nxp.com/mcuxsdk/latest/examples/_boards/mimxrt700evk/examples_shared_readme.html)
- **LX-1** [Ledger · Secure display architecture](https://developers.ledger.com/docs/device-app/explanation/ledger-os/hardware-architecture) · [Ledger Flex secure touchscreen](https://www.ledger.com/academy/topics/ledgersolutions/the-secure-touchscreen-secure-screens-for-ledgers-next-generation-devices) · [Ledger device app design guidelines](https://developers.ledger.com/docs/device-app/integration/design-guidelines/intro)
- **TR-1** [Trezor · Device passphrase behavior](https://trezor.io/guides/backups-recovery/advanced-wallets/what-is-a-passphrase) · [Trezor Safe 5 guide](https://trezor.io/guides/trezor-devices/trezor-safe-5/get-started-with-the-trezor-safe-5)
- **RE-1** [REINER SCT · cyberJack RFID komfort USB-C data sheet](https://www.reiner-sct.com/material/downloads/datenblatt/REINER-SCT-Datenblatt-cyberJack-RFID-komfort-USB-C.pdf)
- **GP-1** [GlobalPlatform · Trusted User Interface PP-Module](https://globalplatform.org/specs-library/trusted-user-interface-pp-module-v1-0-gpt_spe_142/)
- **OP-1** [OP-TEE · Core and shared memory](https://optee.readthedocs.io/en/latest/architecture/core.html#shared-memory) · [Trusted Applications](https://optee.readthedocs.io/en/latest/architecture/trusted_applications.html)
- **TLS-1** [RFC 8446 · TLS 1.3 and 0-RTT replay considerations](https://www.rfc-editor.org/rfc/rfc8446.html#section-8)
