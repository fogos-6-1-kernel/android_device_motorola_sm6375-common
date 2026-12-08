# SPDX-License-Identifier: Apache-2.0
# Merge techpack DT overlays onto the base DTB (matching Motorola-Sedona61 kernel_build).

DTC_BIN := $(HOST_OUT_EXECUTABLES)/dtc$(HOST_EXECUTABLE_SUFFIX)
FDTOVERLAY := $(HOST_OUT_EXECUTABLES)/fdtoverlay$(HOST_EXECUTABLE_SUFFIX)
DTB_OVERLAY_WORK := $(TARGET_OUT_INTERMEDIATES)/DTB_OBJ/overlays
TARGET_KERNEL_BASE_DTB ?= blair-moto-$(TARGET_KERNEL_PROFILE)-base.dtb
TARGET_KERNEL_TECH_DTS ?= \
	$(KERNEL_SRC)/techpack/dt-video/blair-vidc.dts \
	$(KERNEL_SRC)/techpack/dt-bt/blair-bt.dts \
	$(KERNEL_SRC)/techpack/dt-wlan/blair-cnss.dts \
	$(KERNEL_SRC)/techpack/dt-data/blair-ipa.dts \
	$(KERNEL_SRC)/arch/arm64/boot/dts/vendor/qcom/blair-$(TARGET_KERNEL_PROFILE)-tech-fixups.dts

$(INSTALLED_DTBIMAGE_TARGET): $(TARGET_PREBUILT_INT_KERNEL) $(DTC_BIN) $(FDTOVERLAY)
	@echo "Building merged dtb.img ($@)"
	@rm -rf $(DTB_OVERLAY_WORK) && mkdir -p $(DTB_OVERLAY_WORK) $(dir $@)
	$(hide) overlays=""; idx=0; \
	for dts in $(TARGET_KERNEL_TECH_DTS); do \
		pp=$(DTB_OVERLAY_WORK)/$$idx.dts; \
		dtbo=$(DTB_OVERLAY_WORK)/$$idx.dtbo; \
		$(TARGET_KERNEL_CLANG_PATH)/bin/clang -E -P -nostdinc -undef -D__DTS__ -x assembler-with-cpp \
			-I$$(dirname $$dts) -I$(KERNEL_SRC)/include -I$(KERNEL_SRC)/scripts/dtc/include-prefixes \
			-I$(KERNEL_SRC)/arch/$(KERNEL_ARCH)/boot/dts/vendor/qcom -o $$pp $$dts || exit $$?; \
		$(DTC_BIN) -@ -q -I dts -O dtb -o $$dtbo $$pp || exit $$?; \
		overlays="$$overlays $$dtbo"; \
		idx=$$((idx + 1)); \
	done; \
	$(FDTOVERLAY) -i $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/dts/vendor/qcom/$(TARGET_KERNEL_BASE_DTB) -o $@ $$overlays
