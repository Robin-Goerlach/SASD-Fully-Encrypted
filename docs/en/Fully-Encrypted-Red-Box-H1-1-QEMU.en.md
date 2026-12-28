# Fully-Encrypted – Red Box H1.1: virtual OP-TEE lab

**28 December 2026 · Lab probe implementation prepared; actual QEMU execution not yet established**

[Deutsch](../de/Fully-Encrypted-Red-Box-H1-1-QEMU.de.md) · [H1 roadmap](./Fully-Encrypted-Red-Box-H1-Roadmap.en.md) · [Lab sources](../../hardware/red-box/h1.1)

## Objective and limited scope

H1.1 is an isolated synthetic execution experiment. The user TA with UUID 7d1de9b2-7c90-4e6d-935d-275ca29184b7 has exactly one probe command ID and accepts only a known public test value. It returns a defined public value. It rejects incorrect parameter types, incorrect values, and unknown commands. The Linux test client validates the response and requires errors originating from the Trusted Application for negative cases, not just arbitrary failures. There is no authorization function, application protocol, cryptography, or real secret. Do not confuse this with the production file container or later H1.2 code.

## Pinned baseline and reproducible run

- [OP-TEE manifest 4.11.0](https://github.com/OP-TEE/manifest/blob/b95d496b47c6548e3e196adad75e78bde115a18c/qemu_v8.xml); the manifest commit b95d496b47c6548e3e196adad75e78bde115a18c is verified before synchronization; resolved component commits are recorded. QEMU ARMv8-A (virt), 64-bit Linux and user TA. Neither the NXP BSP nor an STM32 emulator. The version number matching the planned NXP fork does not establish ABI compatibility.
- The official [prerequisites](https://optee.readthedocs.io/en/stable/building/prerequisites.html) and [QEMU v8 guide](https://optee.readthedocs.io/en/latest/building/devices/qemu.html#qemu-v8) are baseline references. The [Buildroot examples package mechanism](https://github.com/OP-TEE/build/blob/4.11.0/br-ext/package/optee_examples_ext/optee_examples_ext.mk) integrates the project probe directory into a fresh temporary upstream tree. The project tree is not written back into upstream.
- The reviewed [upstream toolchain rule](https://github.com/OP-TEE/build/blob/4.11.0/toolchain.mk) contains a download with TLS certificate verification disabled. The script replaces only that expected rule in the temporary build with an HTTPS download with verification enabled; unexpected differences abort. The patch difference and downloaded archive hashes are recorded. This does not substitute for independent vendor integrity or supply-chain qualification.
- Rust, fTPM, Xen, SPMC and host directory sharing are unnecessary for this lab configuration and are not enabled. The guest has an RNG source for general OP-TEE operation and no network adapter. The build host needs network access to sources and dependencies. Internal OP-TEE test PTAs are enabled for laboratory purposes only.
- No invocation on a production system and no privilege escalation by the lab script. The GitHub Actions alternative is restricted to standard public-repository runners, bounded to two hours, with read permissions and no secrets, caches or artifact uploads. Ubuntu package installation takes place on the ephemeral CI runner. Network, disk availability or upstream dependencies can prevent a run.

### Running on a prepared Linux x86-64 build host

From the repository root (install appropriate dependencies following upstream documentation; see also the CI workflow):

```sh
bash hardware/red-box/h1.1/run-qemu.sh --preflight
JOBS=4 bash hardware/red-box/h1.1/run-qemu.sh "$HOME/sasd-h11-build"
```

The destination directory must be empty, outside the lab source directory and preferably outside the Git repository; use paths without whitespace/shell metacharacters. Provide sufficient free disk space and RAM for the full upstream build. Preflight checks key commands and shows free disk space; it does not replace the documented upstream prerequisite list. Use a new directory for a new attempt; previous evidence is not automatically deleted.

### Findings and acceptance

| Check | Expected evidence | Preparation status |
| --- | --- | --- |
| H11-01 – Provenance and build | Manifest and resolved revisions, toolchain versions/hashes, TA/client/boot/rootfs hashes, link map hash | Execution open |
| H11-02 – Boot and baseline | QEMU boots, Linux login, OP-TEE `xtest 1001` (Core self tests) succeeds and is not skipped because of a missing test PTA | Not run |
| H11-03 – User TA | Client invokes UUID, expected value returned; project TA secure-world marker | Not run |
| H11-04 – Negative cases | Incorrect value, incorrect parameter types, unknown command: expected error with TA origin in each case; client passes only after all four cases | Not run in QEMU |
| H11-05 – Local preliminary check | Bash/YAML structure and Tcl completeness; native C build with strict warnings and mocked TEE APIs; four synthetic cases | Passed as preliminary check, **not TA/QEMU evidence** |
| H11-06 – Completion | All H11-01 through H11-04 fulfilled, both separate console logs and exit status traceable | Open |

Local finding on 28 December 2026: Debian 13/x86-64, GCC and Bash available, QEMU/ARM cross-compilers and several required tools unavailable. No sudo available; GitHub clone failed certificate verification, Debian package sources timed out. Preflight fails as expected. The local native check used the actual OP-TEE 4.11.0 client header, a temporary API mock, and the project's host/TA C source; all four cases passed. This checks C logic, not actual TEE execution. Bash syntax, Tcl structural completeness and workflow YAML were checked locally. No actual Expect/Buildroot/QEMU execution can be inferred.

The runner writes manifest, public hashes, version details, patch, link map hashes, console logs and exit status under `evidence/`. CI prints only the manifest, hashes and bounded log excerpts; no build images or keys are uploaded. An actual CI run and its definite result must be recorded as separate runtime evidence, not inferred from workflow source as a passing test.

**H1.1 remains open until the original build and runtime evidence exist. H1.2 is not started.**

## First CI run

[Workflow run #1](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted/actions/runs/52277912157) was triggered by the push of [`1d6dd946fbe4c5edf719e4e0cac80c45fb6e4ebc`](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted/commit/1d6dd946fbe4c5edf719e4e0cac80c45fb6e4ebc). Status when checked: `in_progress`. This is a snapshot, not acceptance evidence; the linked run shows the current state. This documentation-only change does not rerun it.
