ARCH:=x86_64
BOARDNAME:=x86_64

DEFAULT_PACKAGES += \
	luci \
	luci-i18n-base-zh-cn \
	luci-i18n-firewall-zh-cn \
	luci-i18n-package-manager-zh-cn \
	openssl-util \
	kmod-wireguard \
	libfuse3 \
	fuse3-utils

define Target/Description
        Build images for 64 bit systems including virtualized guests.
endef
