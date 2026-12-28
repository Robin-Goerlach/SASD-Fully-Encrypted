# Fully-Encrypted – Red Box: H0 Lab Readiness

**28 December 2026 · H0 documentation finding · H1 not ready for execution**

[Deutsch](../de/Fully-Encrypted-Red-Box-H0-Laborbereitschaft.de.md)

## 1. Assessment baseline and boundary

Reviewed project baseline: [main, `daed368c4307d4fba91c117d47be9c8e5adadfd2`](https://github.com/Robin-Goerlach/Fully-Encrypted/commit/daed368c4307d4fba91c117d47be9c8e5adadfd2). The German and English design documents were cross-checked. The reviewed tree contains no device-specific working instructions (AGENTS.md), firmware or TA sources, build artifacts, or completed laboratory records. This document supplements existing plans with a readiness assessment, not new product requirements.

**H0 has been assessed from documentation; lab readiness is not established.** No physical inventory check, compilation, flashing, provisioning, purchase, vendor inquiry submission, or device test was performed. “Open” denotes missing evidence, not proof that equipment is absent. Source findings, vendor statements, functional lab findings, and product approval remain distinct.

### Established design

- [Protection levels](./Fully-Encrypted-Protection-Levels.en.md), [threat model](./Fully-Encrypted-Threat-Model.en.md), [architecture](./Fully-Encrypted-Architecture.en.md), and [trusted paths](./Fully-Encrypted-Red-Box-Trusted-Paths.en.md): The TA decides on all three mandatory factors for the same box, generation, release policy, purpose, operation and session. The unwrapped data key stays inside the protected boundary. Linux and ordinary callers receive no generic unwrap function. An authorized plaintext endpoint has separate trust requirements; a copied container alone transfers no trust. Historical copies retain the conditions of their earlier state; revocation on the active release system is not global revocation of historical copies.
- [Platforms](./Fully-Encrypted-Red-Box-Platforms.en.md), [terminals](./Fully-Encrypted-Red-Box-Terminals.en.md), [STM32 lab setup](./Fully-Encrypted-Red-Box-STM32-Lab-Setup.en.md): STM32U5G9J-DK2 as the first lab terminal and 8MPLUSLPD4-EVK with OP-TEE are reference candidates, not a qualified product platform. The terminal is not a fourth user factor.
- [Minimal pairing PoC](./Fully-Encrypted-Red-Box-Offline-Pairing-PoC.en.md): Direct J7 → CN2 connection, STM32 as TLS 1.3 client, PoC TA as server, Linux exclusively as byte transport. USB CDC ACM remains a candidate. One known pair identity per endpoint, one full handshake, and one synthetic operation per positive run; separate negative runs. No sensors, YubiKeys, real passphrases, containers, or data keys.

### Independently rechecked source finding

The [OP-TEE/TLS assessment](./Fully-Encrypted-Red-Box-OP-TEE-TLS-and-Biometric-Protection.en.md) is supported by renewed inspection of the referenced sources:

- [Manifest](https://github.com/nxp-imx/imx-manifest/blob/imx-linux-wrynose/imx-6.18.54-2.2.0.xml): BSP 6.18.54_2.2.0; [recipe 4.11.0.imx](https://github.com/nxp-imx/meta-imx/blob/ffccad6c7c7c430879db4db47f96c81c2d5bc43e/meta-imx-bsp/dynamic-layers/meta-arm/recipes-security/optee/optee-os_4.11.0.imx.bb) specifies `SRCREV=7fdd331b8c956d198d4c9140436ff29d38e65f1f`.
- [Version header](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/mbedtls/include/mbedtls/build_info.h) names Mbed TLS 3.6.6; [configuration selection](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/mbedtls/include/mbedtls/mbedtls_config.h) points user TAs to [mbedtls_config_uta.h](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/include/mbedtls_config_uta.h). It lacks the TLS switches MBEDTLS_SSL_TLS_C, MBEDTLS_SSL_SRV_C, and MBEDTLS_SSL_PROTO_TLS1_3.
- [NXP source list](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/sub.mk): ssl_msg.c and ssl_tls13_keys.c exist in the tree but are absent from this list, unlike in the [upstream 3.6.6 build](https://github.com/Mbed-TLS/mbedtls/blob/mbedtls-3.6.6/library/CMakeLists.txt). [TA devkit makefile](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/ta/mk/ta_dev_kit.mk): libmbedtls.a is linked depending on CFG_TA_MBEDTLS.

**Consequence:** A directly usable TLS 1.3 server in the user TA is not established for the unmodified reference configuration. The documented missing switches and source entries rule out assuming that the standard library is already fully configured for this purpose. A purpose-built complete TLS port remains a path to investigate. 3.6.8 is only a comparison point; maintenance status and security advisories for the actually selected patch release were not reassessed in H0. No resolved local BSP build, devkit, link result, or handshake was examined.

### Consistency and necessary clarification

No material discrepancy with the initialization brief was identified. Three potential misinterpretations are excluded: (1) The open final terminal selection does not contradict the STM32 lab priority. (2) J7 for separate sensor tests in the [general lab plan](./Fully-Encrypted-Red-Box-Lab-Setup.en.md) is a different topology from J7 → CN2 in H1; do not assume simultaneous use. (3) The functional PoC permits declared synthetic identities and laboratory time but qualifies neither device-key binding to approved firmware nor protected input or trustworthy product time. Existing requirements need no change.

## 2. H0 readiness matrix

| Building block | Intended state | Established state | Missing evidence / status | Phase |
| --- | --- | --- | --- | --- |
| STM32U5G9J-DK2 | Actual lab board, matching revision and UM3223 documentation | Model and vendor reference documented | **Availability open**; board marking, revision, condition, contents | H0/H1 |
| 8MPLUSLPD4-EVK | Actual EVK, supported boot medium, suitable power supply | Reference model and NXP Quick Start Guide documented | **Availability open**; board revision, power supply, boot medium, eMMC | H0/H1 |
| Direct USB connection | Suitable USB-A→USB-C data cable J7→CN2, supported power, valid USB roles | Connection and power plan documented; STM32 JP1 5–6 only for matching revision and USB power according to UM3223 | **Cable availability open**; check actual connectors and power budget; demonstrate stable connection later | H0/H1 |
| STM32 build | Suitable pinned STM32CubeU5 version, toolchain, TLS client/CDC ACM | STM32CubeU5 and CDC ACM candidates | **Build environment open**; version, configuration, reproducible build | H0/H1 |
| NXP build/OP-TEE | BSP, image, bootloader/OP-TEE/client, matching TA devkit and cross-toolchain from same build | Reference and source revision known | **Build environment and TA devkit availability open**; manifest, layers/patches, export, ABI, artifact hashes and baseline/runtime evidence | H0/H1 |
| TLS and platform services | Complete maintained TLS/X.509/PSA build on both endpoints; TA server, entropy, key access, local validity checks | Negative standard configuration finding; TL-01–TL-05 documented | Open; complete source/configuration review including symbol ownership, maintenance/security advisories, runtime resources and link evidence | H1 |
| Lab identities/transport | Local lab CA, exactly one enrolled pair, foreign test identities, Linux relay carrying only TLS | PO-04/06/07 and PC-01–05 planned | Open; lab station, roles/public fingerprints, valid and expired certificates, controlled time, relay artifact and status boundary | H1 |
| Protected input/display | Qualified boot chain, isolated touch/display path, buffers and debug state | Concept and ST-A02/03/04/05, KP-01–05 | Open; no real passphrase in H1 | H2 |
| External authenticator/biometrics | YubiKey 5C NFC, PIV (reference slot 9C, PIN/touch Always where supported); fresh approved sensor path | Candidates and plans; RealSense F505/F505L and IriShield BK2121U not qualified | Open; inventory, key provenance/confirmation, SE-01–05 and BL-F/B/R/I | H3/H4 |
| Persistence/replacement | Independent rollback protection for TA and sensor states; verified equivalent spare | eMMC RPMB candidate, no proof of active qualified storage | Open; BOTH state boundaries, transition/revocation, power failure, backup/migration and historical copies | H4 |

## 3. H1 decision gate

**Before H1 preparation:** Inventory both boards, revisions, power supply, boot medium, cable, and existing build computer/toolchains/devkit with their availability status; identify missing items. No purchase. Subsequent preparation, including software/firmware work, requires a separate assignment.

**Before the actual H1 handshake run (entry criteria, PO-01–07, TL-01–05):**

1. Reference topology and power verified against the concrete board revisions. Recoverable lab boot state; documented USB roles and functional OP-TEE/USB baseline test. No production devices.
2. Versions and hashes of BSP/layers/patches, boot artifacts, TA devkit/ABI, toolchains, STM32CubeU5, firmware, TA, and relay pinned. Library releases for both roles selected based on maintenance and security advisories; complete TLS/X.509/PSA build and unambiguous symbol ownership evidenced by link map. No uncoordinated duplicate implementations.
3. Suitable randomness and key access for each endpoint and locally verifiable certificate validity documented and operational for the lab. Plausible controlled lab time counts only as such; do not disable validation. Separate synthetic lab identities and negative certificate cases prepared; expected peer public keys and roles independently verified on both sides before enrollment. No secrets in the report.
4. Full TLS 1.3 profile, certificate verification and peer binding enabled on both ends; no 0-RTT, resumption, or version fallback. Traceable build boundary between STM32, TA and normal relay, bounded buffers and cancellation logic. Runtime state, debug limits and synthetic test value defined. Network disconnected during the test.

**Evidence to obtain during H1:** PC-01 through PC-05, including actual TLS endpoint placement from BOTH build and runtime evidence, successful mutual identity verification, offline cold boot, exactly one successful synthetic operation, separate rejections of foreign peers (including same lab CA), expired credentials and old operations, cancellation/restart and bounded resources. Repetition after interruption must start afresh. A successful build alone is not handshake evidence. An agreed lab budget recorded in advance for heap, stack, buffers, duration and repetitions does not replace measurement.

**Abort/stop:** Unverifiable power supply, mismatched devkit or ABI, incomplete build, uncertain key access or entropy, or no plausible local time basis: do not advance to the handshake run. For incorrect endpoint placement, exposed channel secrets, missing peer verification, prohibited TLS mode, accepted negative case, uncontrolled resource use or inconsistent state, stop the run and record the finding. Interruptions deliberately scheduled as negative cases pass only if discarded safely as specified by PC-04. Record USB or Linux TLS functional tests separately if applicable; never count them as a successful STM32↔TA pairing.

### Expected evidence artifacts for the later run

- Revision and topology record, power/USB/boot/debug state, offline evidence, artifact manifest with public hashes and reproducible build details.
- Resolved NXP recipe, TA devkit/ABI, build configurations, link maps/symbol inventory, provenance of the running firmware/TA, and documented minimal shared-memory/relay interface; permitted redacted transport observations. Ciphertext alone is insufficient.
- Public lab identity fingerprints, roles, validity/time basis and permitted status output; no private keys, real passphrases, session secrets, biometric data or reusable authorization material.
- PC-01–05 run record: date, test ID, expected/observed behavior, result (passed/failed/blocked/not run), evidence, handshake/resource measurements, repetitions and stop reason. Reference KP/ST-A requirements; leave product checks separately open.

## 4. Dependencies only for H2–H4

H2: ST-A02–05 (protected display, input, buffers, boot/debug state); H3: actively confirmed token and sensor path, [sensor evidence](./Fully-Encrypted-Red-Box-Sensor-Evidence.en.md), [vendor inquiries](./Fully-Encrypted-Red-Box-Vendor-Inquiries.en.md), [open vendor evidence](./Fully-Encrypted-Red-Box-Open-Vendor-Evidence.en.md) SE-01–05, RS-01–06/IT-01–06. RealSense: protected sessions and downgrade documented, binding to actual enrollment/rollback protection open. IriShield: local gallery, comparison distance and separately signed exports documented, association of fresh PAD-checked capture with the template actually compared open. Only evidence Path A (authenticated specific statement) or B (enforced administration plus fresh PAD-checked capture) is eligible.

H4: [OP-TEE/biometric protection](./Fully-Encrypted-Red-Box-OP-TEE-TLS-and-Biometric-Protection.en.md) BR-01–06 and [13 biometric lab cases](./Fully-Encrypted-Red-Box-Biometric-Lab-Plan.en.md), particularly BL-R01–04 and BL-I01–02, VA-01–07. RPMB requires independent qualification for TA state; it does not automatically protect the sensor gallery. Vendor responses on freshness, PAD, actual enrollment, administration, rollback protection and offline licensing block H3/H4, **not H1**. No renewed sensor research and no presumed receipt of vendor answers. Arduino remains optional and outside the trust path.

H0 introduces no new implementation requirement for the software workstream: only the already specified operation/container binding, error states and key responsibility remain interface conditions for later integration. The passphrase-protected software container is independent.

## 5. H0 conclusion

**H1 is plannable, but neither prepared nor cleared for execution.** Unconfirmed lab inventory and missing build/devkit evidence are open readiness prerequisites. The specifically established technical bottleneck is the absence of a directly available complete TLS 1.3 server in the reference TA standard build; its purpose-built port has not been demonstrated in practice. All PC tests remain not run.

**Smallest next action (separate assignment):** perform a purely inventory- and version-based check of the minimal setup: record both boards and revisions, power supply/boot medium, suitable data cable and existing build computer/toolchains/TA devkit with status available/unavailable/unconfirmed. Expected evidence: a completed, non-secret H0 matrix with appropriate vendor references and inventory evidence; then decide whether preparation under TL-01–05 can start. No purchasing or build work in this block.
