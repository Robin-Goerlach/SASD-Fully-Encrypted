# Fully-Encrypted – Minimal Offline Pairing PoC

**27 December 2026 · Test plan, no implementation**

[Deutsche Fassung](../de/Fully-Encrypted-Red-Box-Offline-Kopplung-PoC.de.md)

## 1. What the PoC answers

After enrollment, can an **STM32U5G9J-DK2** and an **OP-TEE Trusted Application (TA) on the i.MX 8M Plus** establish a **mutually authenticated TLS 1.3 connection** without a network while Linux handles only transport?

The evidence requires **one enrolled device pair, one cable, one full handshake, and one synthetic test exchange**. The PoC uses **only synthetic application data**. Real container passphrases, data keys, and biometric data belong to later full integration. The YubiKey, sensor, and final unlock interface are unnecessary for this run. A passing run demonstrates pairing in the tested laboratory configuration. It does not qualify protected input or the three-factor release policy. The governing requirements are KP-01 through KP-05 and ST-A03 through ST-A05 in the [STM32 lab setup](./Fully-Encrypted-Red-Box-STM32-Lab-Setup.en.md) and the [trusted paths](./Fully-Encrypted-Red-Box-Trusted-Paths.en.md).

## 2. Building blocks

| Building block | Minimum responsibility |
| --- | --- |
| **PO-01 · Two boards and USB** | **STM32U5G9J-DK2** as the TLS client, **i.MX 8M Plus EVK** with OP-TEE as the TLS server. Connect STM32 application port **CN2** to EVK host port **J7** and verify power as described in the STM32 lab plan. Use a direct connection for the first run. (ST-1) |
| **PO-02 · STM32 firmware baseline** | Pin a STM32CubeU5 version suitable for the DK2. It needs USB device transport, a TLS 1.3 client, access to the local lab identity key, a source of randomness, and a defined time source. USB CDC ACM is the initial candidate for a reliable byte stream. The interface serves as neither a keyboard nor a network adapter for this PoC. (ST-1) |
| **PO-03 · OP-TEE baseline and separate PoC TA** | Use the NXP BSP and matching TA devkit from the same build. The PoC TA handles the TLS server, peer verification, short test operations, and generation of a synthetic result. The TLS state stays in the TA. The TA exposes only the intended pairing test operations. (OP-1) |
| **PO-04 · Linux transport process** | Connects the USB byte stream to the TA through the OP-TEE client API. It relays TLS data bidirectionally with bounded buffers and handles backpressure, partial transfers, and disconnection. It contains no TLS endpoint and has neither the lab identity private keys nor session secrets. USB packet boundaries are not application or TLS boundaries. (OP-1, MT-1) |
| **PO-05 · Maintained TLS library on both endpoints** | **Mbed TLS** is the initial porting candidate. Before selection, confirm a maintained patch release, the exact configuration, mutual X.509 verification in the TLS 1.3 client and server, I/O callbacks, randomness, time, key use, and memory use on both targets. Existing Mbed TLS cryptographic code in the OP-TEE core does not establish a complete TLS server inside a TA. (OP-1, MT-1) |
| **PO-06 · Offline lab enrollment** | A dedicated enrollment station with a local lab CA, two distinct endpoint identities, and a traceable enrollment record. Each endpoint receives the expected public key and role of its peer through verified lab enrollment. The CA private key stays at the enrollment station. |
| **PO-07 · Test equipment and evidence** | One known pair, separate lab identities for negative cases, a small synthetic message, and documented disconnection cases. Record versions, public fingerprints, state transitions, and results. An Arduino can serve as an independent button or measurement fixture. |

**First feasibility check.** Before running the boards, determine which TLS stack components can actually be linked and run in the selected TA devkit, which platform services are missing, and whether a secure randomness source and suitable time source are available. The protected TLS endpoint must run only at its designated location. If the TLS 1.3 server cannot run inside the TA, the pairing evidence is blocked. A passing USB functional test can be reported separately. (OP-1, MT-1)

## 3. Minimum pairing profile

1. **Pre-enroll one pair.** The STM32 and TA use distinct lab identities. Each endpoint verifies the certificate chain, validity, role, and explicitly enrolled public key of its peer. Issue credentials for their respective TLS roles. This includes expected server identity on the STM32 and expected client identity in the TA. An unfamiliar identity must fail even if its certificate was issued by the same lab CA. USB identifiers, device aliases, and a first-seen identity supplied by the host cannot establish trust. (TLS-1)
2. **Establish mutual TLS 1.3.** Handshakes run in the STM32 firmware and in the PoC TA. Linux only relays TLS data between them. The PoC uses no early data, session resumption, or version fallback. A network, online identity service, and online certificate checks are outside the run. Enrollment state and certificate time validity are checked locally. An untrustworthy clock remains an open evidence item without disabling certificate validity checks. (OP-1, TLS-1)
3. **Complete one synthetic operation.** After full mutual authentication, the TA creates a fresh, single-use reference for a test operation. It sends a request over the protected channel. The STM32 replies with a fixed synthetic test value for that reference. The TA evaluates it once and reports only the test status to the lab. The exchange represents no container release. A second run after completion or cancellation starts with a new handshake and a new operation.
4. **Disclose the lab trust baseline.** Prefer generating keys at the endpoints and using them only there. If the initial functional run uses dedicated test keys, document their origin, access, and storage. Open debug, a test key, or a time source controlled only in the laboratory can support a functional test. Non-exportable device keys and an approved device state require separate evidence. Missing or implausible time blocks proof of offline certificate validity.

## 4. Test cases and interpretation

| ID | Test | Expected outcome |
| --- | --- | --- |
| **PC-01 · Endpoints and transport** | Review build mapping and the provenance of running components. Observe the synthetic exchange through the USB transport. | The STM32 client and the TA are the TLS endpoints. Linux and its shared memory contain only transport data and permitted test status. Support the finding with artifact and interface reviews. An encrypted trace alone cannot locate a TLS endpoint. |
| **PC-02 · Known pair offline** | Connect the pre-enrolled endpoints after a cold start with network connections cut. | TLS 1.3 verifies both expected identities. Exactly one current synthetic operation succeeds without a network service. |
| **PC-03 · Wrong peer** | Test each side separately with an unenrolled lab identity, including a different valid certificate issued by the same lab CA. | Both endpoints refuse the synthetic exchange in their respective directions. Missing peer proof never produces an anonymous channel or a different certificate policy. |
| **PC-04 · Interruption and restart** | Disconnect during the handshake and during the test operation. Reconnect and use an old test reference as a controlled negative case. | Discard the interrupted operation. The old reference cannot succeed. The known pair can then work again through a new full handshake with a fresh reference. |
| **PC-05 · Validity and resources** | Check the documented local certificate time source and an expired lab credential. Measure handshake time, memory use, and state after repeated interruptions. | Lab certificate validation remains active and rejects the expired case. Resource use and failure states remain measurable and bounded. A missing trustworthy time source is a distinct unresolved finding. |

**Completion criterion.** The minimal pairing PoC passes functionally when the positive offline run and controlled rejections are reproducible and endpoint placement is documented. USB-only testing, desktop TLS, or a TLS endpoint outside the TA cannot establish this pairing result. A functional finding supports further lab integration. The future Red Box still requires evidence for protected I/O, non-exportable keys bound to approved device state, protected state, and joint verification of all three factors.

## 5. Role of Arduino

| Use | Assessment |
| --- | --- |
| **An existing Arduino Uno R3 or Uno R4 Minima** | Suitable for a separate lab button, a status indicator, or timing measurement in functional tests. It observes only public test events such as “run started” and “run ended.” An Arduino LED is not a trusted Red Box indicator. (AD-1) |
| **Arduino Nano 33 IoT** | Arduino documents a security chip. This is a building block for separate device identity experiments. Its documentation does not establish a complete protected passphrase, display, and OP-TEE channel for Red Box. An extra board would fill no mandatory gap in this PoC. (AD-2) |
| **Arduino IDE or STM32duino for this DK2** | The manufacturer documents Arduino-compatible expansion connectors. This identifies the expansion connectors. The reviewed STM32duino board list does not list the exact STM32U5G9J-DK2 as a supported board. TrustZone, firmware, and user input would need qualification as a separate integration. STM32CubeU5 is the reference firmware environment. (ST-1, AD-3) |

**Smallest practical starting point.** STM32 DK2, i.MX 8M Plus EVK, suitable USB data cable, STM32CubeU5, the NXP BSP and matching TA devkit, TLS library, small Linux transport process, and one pair of pre-enrolled lab identities. Arduino is optional and remains outside the trusted path.

## References

- **ST-1** [STMicroelectronics · UM3223, STM32U5G9J-DK2 hardware manual](https://www.st.com/resource/en/user_manual/um3223-discovery-kit-with-stm32u5g9zj-mcu-stmicroelectronics.pdf) · [STM32CubeU5](https://www.st.com/en/embedded-software/stm32cubeu5.html)
- **OP-1** [OP-TEE · Trusted Applications and TA devkit](https://optee.readthedocs.io/en/latest/building/trusted_applications.html) · [Core and shared memory](https://optee.readthedocs.io/en/latest/architecture/core.html#shared-memory) · [Cryptographic implementation](https://optee.readthedocs.io/en/latest/architecture/crypto.html)
- **MT-1** [Mbed TLS · Porting to a new environment](https://mbed-tls.readthedocs.io/en/latest/kb/how-to/how-do-i-port-mbed-tls-to-a-new-environment-OS/) · [Mbed TLS 3.6.8 release](https://github.com/Mbed-TLS/mbedtls/releases/tag/mbedtls-3.6.8)
- **TLS-1** [RFC 8446 · TLS 1.3](https://www.rfc-editor.org/rfc/rfc8446.html) · [RFC 9325 · Recommendations for secure TLS and DTLS use](https://www.rfc-editor.org/rfc/rfc9325.html)
- **AD-1** [Arduino · UNO R3](https://docs.arduino.cc/hardware/uno-rev3/) · [UNO R4 Minima](https://docs.arduino.cc/hardware/uno-r4-minima/)
- **AD-2** [Arduino · Nano 33 IoT](https://docs.arduino.cc/hardware/nano-33-iot/)
- **AD-3** [STM32duino · Supported boards](https://stm32duino.github.io/dev/supported-boards/)
