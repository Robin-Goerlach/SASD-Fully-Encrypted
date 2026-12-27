# Fully-Encrypted – STM32 Red Box Lab Setup

**27 December 2026 · Setup and acceptance plan**

[Deutsche Fassung](../de/Fully-Encrypted-Red-Box-STM32-Laboraufbau.de.md)

## 1. Objective and boundary

An **STM32U5G9J-DK2** is intended to act as a separate terminal for entering the container passphrase and displaying the box and operation confirmed by Red Box. An **i.MX 8M Plus EVK** runs OP-TEE. The Red Box Trusted Application (TA) retains responsibility for the release policy, passphrase verification, and the data key. The **separate YubiKey** and **fresh iris or facial verification** remain part of the same unlock operation. The STM32 is an input device with its own evidence of trust. It adds no user factor and receives no data key.

This plan elaborates the [input terminal assessment](./Fully-Encrypted-Red-Box-Terminals.en.md), [trusted paths](./Fully-Encrypted-Red-Box-Trusted-Paths.en.md), and [general lab setup](./Fully-Encrypted-Red-Box-Lab-Setup.en.md). It defines checks for future setups. Suitable firmware, a qualified USB channel, and the complete Red Box run still need to be demonstrated.

## 2. Bench setup and pinned references

| Device or connection | Reference and role |
| --- | --- |
| **i.MX 8M Plus EVK 8MPLUSLPD4-EVK** | Power the board through **J5** as specified by NXP. **J7** is the USB-A host port for the first run. The optional **J23** debug connector is for bring-up only. The board runs Linux in the transport domain and OP-TEE with the planned TA. |
| **STM32U5G9J-DK2** | Application USB-C port **CN2** operates as a USB sink and is the candidate for the USB device link. **CN8** is the separate ST-LINK and diagnostics connection. The on-board **800 × 480** display connects through **CN3**. Touch uses **I²C2** on the board. Use the actual board marking and revision and the connector and power tables in UM3223. |
| **Initial data and power path** | For the terminal-only run, use a direct USB data cable from **J7 to CN2**. UM3223 specifies position **5–6** on **JP1** for application USB power. Check power budget, stability with the display active, and selection of one supported power source. A separately powered USB data hub for the terminal, YubiKey, and sensor is a second topology to record separately. |
| **External YubiKey and sensor** | The YubiKey and the biometric sensor retain separate paths from the terminal. They remain disconnected in component tests or are used in an explicitly marked simulation. The integrated run is the first to use the enrolled YubiKey and an approved sensor for the test environment. |
| **Lab computer and evidence storage** | The computer is for version checks and diagnostics. Disconnect ST-LINK **CN8**, EVK debug **J23**, and other diagnostic connections for the release-equivalent offline run. Disconnected cables do not establish the actual debug access state. Keep plaintext passphrases, keys, biometric data, and full traces with sensitive values out of the evidence record. |

Connector details follow UM3223, particularly its power and application USB sections, and the NXP Quick Start Guide. Verify actual USB roles and stable operation separately. ST documents **LD5** as an indication of USB host power. The trusted state indicator suggested by the concept image needs a distinct, trust-controlled path. (ST-1, NX-1)

**Software and hardware baseline.** The **NXP Linux BSP 6.18.54_2.2.0** specified in the general lab plan remains the first reference for the NXP EVK. Record actual bootloader, firmware, OP-TEE, TA, and OP-TEE client versions against the vendor manifest. For the STM32, pin a STM32CubeU5 version suitable for the exact board, the toolchain, firmware hash, USB mode, and boot and debug state. **USB CDC ACM** is a candidate for reliable byte transport over application USB. Confirm that the selected driver functions on the exact build. The security checks address the endpoints and release policy. (ST-2, NX-1, OP-1)

## 3. Trusted offline pairing

| ID and phase | Procedure and expected evidence |
| --- | --- |
| **KP-01 · Establish identities** | Use distinct device-bound identities for the terminal and the TA. The private channel keys are intended to be generated and used exclusively in their respective protected environments. An offline enrollment record binds both public identities, their roles, the corresponding device identifier, and approved firmware or TA version. Linux may relay identity data but does not choose the accepted peers. |
| **KP-02 · Confirm initial pairing** | Perform first enrollment at a controlled station before use. Both endpoints verify the intended peer against independently verified enrollment data. Confirmation uses a qualified local path. A first-seen key, short code supplied only by Linux, or matching USB serial number is insufficient. If protected confirmation or provisioning of the pairing identity is unproven, this step remains limited to synthetic lab identities. |
| **KP-03 · Channel in protected endpoints** | The reference profile is **mutually authenticated TLS 1.3** over reliable USB transport. The STM32 and TA are the intended protected endpoints. The lab design assigns the TLS client role to the terminal and the TLS server role to the TA. The Linux process only relays bytes. The full handshake with mutual verification must complete before box details or entry data is sent. Early data and session resumption are disabled in the initial acceptance profile. The profile binds protected key use to the approved state as well as verifying certificates. |
| **KP-04 · Bind input to one operation** | The TA supplies the authenticated box reference, purpose, and fresh operation reference. The terminal displays the expected box, purpose, and protected entry state. After local confirmation, the passphrase reaches the TA exclusively through the protected channel. The TA checks it with the enrolled YubiKey and fresh biometrics for the same box, generation, release policy, and session. **Continue** completes the entry step. Final key release remains with the TA. |
| **KP-05 · Failures and lifecycle** | Power loss, disconnection, local cancellation, expiry, or an unapproved device state keeps the box locked. Discard the operation. A new attempt requires a fresh operation and cannot reuse a stored result. Protect pairing data and retry counters across restart and restore. The offline status of approved identities and firmware versions must be locally verifiable. Uncertain time or approval status keeps the channel unavailable for unlock operations. Renewal and replacement require an operation authorized under the previous complete Red Box policy. |

For KP-03, qualify the TLS library’s maintenance and portability, available resources, randomness, protected time source, and actual access to channel keys in the target build. A signature made with a key establishes possession of that key. It does not by itself establish the approved firmware version. For both endpoints, demonstrate how their approved boot and execution state enforces or provides evidence of key use. A software certificate on an open lab setup provides evidence for a functional test only. (GP-1, OP-1, TLS-1)

## 4. Test phases and acceptance criteria

1. **Phase A · Bring-up with synthetic data.** Check board revisions, power, and connectors separately. Record display, touch, USB, and OP-TEE baseline checks using vendor and OP-TEE tools. The goal is reproducible setup and interaction. Input and transport evidence at this stage is functional lab evidence.
2. **Phase B · Terminal and TA with lab identities.** Verify USB transport, complete mutual authentication, trusted display association, and cancellation cases using a synthetic passphrase. Checks that require a protected production configuration remain blocked. Label any simulation explicitly.
3. **Phase C · Release-equivalent full setup.** Add a real YubiKey and fresh sensor evidence only after demonstrating the boot chain, isolated input and output, protected state, and the actual TA endpoint. Irreversible boot or storage provisioning belongs in a separately authorized future run on designated lab devices.

| ID | Procedure | Acceptance criterion |
| --- | --- | --- |
| **ST-A01 · Cabling and operating state** | Record board revisions, connectors, power mode, USB roles, and cold boot result. Exercise direct and hub attachment separately. | Stable boot without the debug link in the reference topology. Record separate evidence for a different configuration. |
| **ST-A02 · Display and entry** | Use two known boxes, including same-name entries with distinguishing references, and an administrative operation as controlled examples. Check longer synthetic input and special characters under the predefined profile. | The protected display identifies the box and purpose. Linux can neither supply a valid display nor read input events or the plaintext passphrase. Cancellation discards input. Display, touch, relevant buffers and controllers, DMA, and the state indicator are accounted for in the isolated path. |
| **ST-A03 · Pairing and device state** | Compare a known pair with an unenrolled terminal, a different TA, and an unapproved firmware version. | Only the enrolled pair in an approved state can start a valid entry operation. Document peer verification and binding to approved key use at both endpoints. |
| **ST-A04 · TLS endpoint placement** | Review firmware and TA boundaries and permissible transport diagnostics with test data. Disconnect CN8 and J23 for the release-equivalent setup. | TLS terminates inside the approved endpoints. Linux and non-secure shared memory receive no plaintext or usable channel secrets. Observing ciphertext alone is insufficient evidence of endpoint placement. |
| **ST-A05 · Operation, cancellation, and restart** | Submit an entry for the intended box. Use a different purpose, another box, expired operation, disconnected USB path, and restart as controlled negative cases. | Input and display are valid only for the authenticated operation. Expired and ended operations cannot release access. Buffers are discarded. Resumption requires a fresh complete operation. |
| **ST-A06 · Complete policy offline** | Cold boot provisioned devices with all network and debug links disconnected. Record the first run and the restart after at least 24 hours specified in the general lab plan separately. Run a positive case with a copied container and then omit each factor in turn. | Data use requires the container passphrase, active confirmation from the enrolled YubiKey, and fresh approved biometrics for the same operation. Passphrase submission alone releases neither data nor keys. Unlock requires no identity or license fetch. |
| **ST-A07 · Replacement, update, and state** | Test planned terminal replacement, a changed approved software version, and restoration using an already approved spare. | Old or removed pairings do not regain validity across restart or restore. An approved spare follows the existing administrative policy and satisfies all factors again. Retry and enrollment state retain their meaning on the release component under test. Approval of this state makes no claim of cross-device revocation of historical container copies. |
| **ST-A08 · Usability and measurements** | Repeat the target display, test character repertoire, and cancellation flow. Record display and entry, handshake, and full release timing separately. | The interface stays unambiguous and usable without unsolicited exposure of the secret. Measurements and observations are reproducible. A functional bench run is not production approval. |

## 5. Evidence and limits of automated checks

For each run, record the test ID, board revisions, topology, power mode, evidenced boot and debug state, versions, firmware and image hashes, local trust data version, network status, expected and actual behavior, and supporting evidence. The result states are **passed**, **failed**, **blocked**, and **not run**. A blocked security requirement remains visible even if the terminal and TA can exchange data on the open lab setup.

A synthetic functional run can repeat transport, display copy, and failure behavior checks. Evidence for exclusive control of display and touch, authenticated endpoints, actual key use, a trustworthy offline time source, and all three factors acting together requires the release-equivalent hardware setup. The [concept image](../assets/red-box-passphrase-concept.png) is an interaction reference. No hands-on tests were conducted for this document.

## References

- **ST-1** [STMicroelectronics · UM3223, STM32U5G9J-DK2 hardware manual](https://www.st.com/resource/en/user_manual/um3223-discovery-kit-with-stm32u5g9zj-mcu-stmicroelectronics.pdf)
- **ST-2** [STMicroelectronics · STM32CubeU5 security functions](https://www.st.com/en/embedded-software/stm32cubeu5.html) · [STM32CubeU5 package and example list](https://github.com/STMicroelectronics/STM32CubeU5)
- **NX-1** [NXP · i.MX 8M Plus EVK Quick Start Guide](https://www.nxp.com/docs/en/quick-reference-guide/8MPLUSEVKQSG.pdf) · [NXP i.MX Linux manifests](https://github.com/nxp-imx/imx-manifest)
- **OP-1** [OP-TEE · Core and shared memory](https://optee.readthedocs.io/en/latest/architecture/core.html#shared-memory) · [Secure storage](https://optee.readthedocs.io/en/latest/architecture/secure_storage.html) · [OP-TEE test suite](https://optee.readthedocs.io/en/latest/building/gits/optee_test.html)
- **GP-1** [GlobalPlatform · Trusted User Interface PP-Module](https://globalplatform.org/specs-library/trusted-user-interface-pp-module-v1-0-gpt_spe_142/)
- **TLS-1** [RFC 8446 · TLS 1.3](https://www.rfc-editor.org/rfc/rfc8446.html) · [0-RTT and Replay](https://www.rfc-editor.org/rfc/rfc8446.html#section-8)
