# SPDX-License-Identifier: Apache-2.0
# Package board DTBO image in the order required by the bootloader.

MKDTBOIMG_BIN := $(BUILD_TOP)/prebuilts/kernel-build-tools/linux-x86/bin/mkdtboimg
TARGET_KERNEL_DTBOS ?= blair-$(TARGET_KERNEL_PROFILE)-evt-overlay.dtbo blair-$(TARGET_KERNEL_PROFILE)-dvt1-overlay.dtbo

$(BOARD_PREBUILT_DTBOIMAGE): $(TARGET_PREBUILT_INT_KERNEL)
	@echo "Building dtbo.img ($@)"
	@mkdir -p $(dir $@)
	$(hide) $(MKDTBOIMG_BIN) create $@ --page_size=$(BOARD_KERNEL_PAGESIZE) --version=0 \
		$(addprefix $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/dts/vendor/qcom/,$(TARGET_KERNEL_DTBOS))
