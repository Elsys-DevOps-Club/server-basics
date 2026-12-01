DEVICE ?= zbt-wr8305rt
include devices/$(DEVICE)/device.mk

RELEASE   ?= 22.03.7
MIRROR    ?= https://archive.openwrt.org
TARGET_URL := $(MIRROR)/releases/$(RELEASE)/targets/$(TARGET)/$(SUBTARGET)
IB_NAME   := openwrt-imagebuilder-$(RELEASE)-$(TARGET)-$(SUBTARGET).Linux-x86_64
IB_TAR    := $(IB_NAME).tar.xz

CACHE     := .cache
BUILD     := build/$(DEVICE)
OUT       := out/$(DEVICE)

.PHONY: image clean distclean provision

image: $(CACHE)/$(IB_NAME)/.ok
	rm -rf $(BUILD)/files && mkdir -p $(BUILD)/files
	cp -a common/files/. $(BUILD)/files/
	[ ! -d devices/$(DEVICE)/files ] || cp -a devices/$(DEVICE)/files/. $(BUILD)/files/
	chmod 0755 $(BUILD)/files/etc/uci-defaults/*
	$(MAKE) -C $(CACHE)/$(IB_NAME) image \
		PROFILE="$(PROFILE)" \
		PACKAGES="$(PACKAGES)" \
		FILES="$(CURDIR)/$(BUILD)/files" \
		BIN_DIR="$(CURDIR)/$(OUT)"
	cd $(OUT) && sha256sum *.bin > sha256sums

$(CACHE)/$(IB_NAME)/.ok:
	mkdir -p $(CACHE)
	cd $(CACHE) && curl -fsSLO $(TARGET_URL)/$(IB_TAR)
	grep -F " *$(IB_TAR)" imagebuilder.sha256 | (cd $(CACHE) && sha256sum -c -)
	tar -C $(CACHE) -xf $(CACHE)/$(IB_TAR)
	sed --in-place 's|https://downloads.openwrt.org|$(MIRROR)|' $(CACHE)/$(IB_NAME)/repositories.conf
	touch $@

provision:
	./provision.sh

clean:
	rm -rf build out

distclean: clean
	rm -rf $(CACHE)
