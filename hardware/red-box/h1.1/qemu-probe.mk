# SPDX-License-Identifier: MIT
# Loaded as a second makefile after the pinned upstream qemu_v8.mk.
# Reuses the upstream boot and QEMU argument construction.
.PHONY: sasd-h11-probe
sasd-h11-probe:
	ln -sf $(ROOT)/out-br/images/rootfs.cpio.gz $(BINARIES_PATH)/
	cd $(BINARIES_PATH) && \
		QEMU="$(QEMU_BIN)" QEMU_ARGS="$(QEMU_CHECK_ARGS)" \
		expect "$(SASD_H11_EXPECT)"
