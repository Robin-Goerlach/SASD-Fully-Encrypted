# Fully-Encrypted – Red Box: Hardware-independent H1 roadmap

**28 December 2026 · H1.1 start authorized; H1.2–H1.5 remain decision gates**

[Deutsch](../de/Fully-Encrypted-Red-Box-H1-Roadmap.de.md)

## Baseline and decision

The owner confirmed that neither the STM32U5G9J-DK2 nor the NXP 8MPLUSLPD4-EVK is available. Physical lab readiness from [H0](./Fully-Encrypted-Red-Box-H0-Lab-Readiness.en.md) is consequently blocked; the cable, board revisions and concrete target build environments remain unconfirmed. This does not prevent preparatory QEMU work. The repository is now named [SASD-Fully-Encrypted](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted). The [original hardware brief (German)](../de/Fully-Encrypted-Initialisierungsprompt-Hardware.de.md) and [responsibilities](./Fully-Encrypted-Chat-Responsibilities.en.md) remain applicable. This update changes neither protection levels nor product requirements.

H1 is divided into five small, independently verifiable stages. The [offline pairing PoC](./Fully-Encrypted-Red-Box-Offline-Pairing-PoC.en.md), [STM32 lab setup](./Fully-Encrypted-Red-Box-STM32-Lab-Setup.en.md), and [OP-TEE/TLS source assessment](./Fully-Encrypted-Red-Box-OP-TEE-TLS-and-Biometric-Protection.en.md) remain authoritative. Virtual tests use synthetic data only.

| Stage | Objective | Evidence required for completion | Dependency |
| --- | --- | --- | --- |
| [H1.1 – Virtual development environment](./Fully-Encrypted-Red-Box-H1-1-QEMU.en.md) | Boot a pinned OP-TEE reference on QEMU ARMv8-A; invoke a minimal project-owned user TA through a normal client | Resolved manifest, toolchains, build, TA UUID and artifact hashes; OP-TEE baseline test, positive and negative TA invocations, separate normal-/secure-world runtime evidence | No boards, no TLS |
| H1.2 – TLS integration | Integrate a complete, maintained TLS 1.3 server in the user TA | TL-01–05: configuration, TLS/X.509/PSA, unambiguous symbol ownership, link map, entropy/key/time services, resources | H1.1 passed; new bounded assignment |
| H1.3 – Virtual offline pairing | Host test client replaces STM32 for functional testing only; Linux relays TLS bytes | Mutual identity verification using lab certificates; one fresh synthetic operation; PC-01–05 adapted to virtual topology, including negative/interruption cases, no external network dependency during test | H1.2 passed |
| H1.4 – Target platform builds | Build NXP BSP with matching TA devkit and STM32CubeU5 with concrete ARM firmware toolchain | NXP-specific build and STM32 firmware build, exact revisions/ABI, hashes/link maps, outstanding platform-specific services. A cross-build is not a target hardware run | H1.3 passed; no boards needed for build |
| H1.5 – Physical offline pairing | EVK J7 → STM32 CN2; complete TLS 1.3 handshake plus synthetic operation | Full original PC-01–05 acceptance on both intended boards; endpoint placement, power/USB/boot evidence | H1.4 passed; both boards and H0 entry criteria fulfilled |

## H1.1 acceptance boundary

The initial baseline is upstream OP-TEE 4.11.0 with the QEMU v8 manifest, not the NXP fork. Identical version numbers do not imply identical configurations. Later NXP integration requires separate evidence. The [official QEMU guide](https://optee.readthedocs.io/en/latest/building/devices/qemu.html#qemu-v8) covers the reference environment. Check the [prerequisites](https://optee.readthedocs.io/en/stable/building/prerequisites.html) for the actual build host.

H1.1 passes only when the baseline and a project-owned user TA invocation have been built and executed in the emulated environment, with documented negative cases rejected. A native host test or static inspection does not substitute. Record any deviation, missing resource or unavailable test as open/blocked. The QEMU host controls the emulation; this does not demonstrate physical protection, secure boot, RPMB qualification or product approval. The H1.1 TA implements neither TLS nor authorization, real keys, passphrases, containers or sensor logic.

H2–H4 and vendor questions remain unchanged. No interference with the independently developed software container; no purchase, irreversible provisioning or device modification. Only demonstrated completion of H1.1 opens H1.2.
