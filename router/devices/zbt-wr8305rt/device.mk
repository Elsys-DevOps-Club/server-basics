TARGET    := ramips
SUBTARGET := mt7620
PROFILE   := zbtlink_zbt-wr8305rt

PACKAGES  := \
	-ppp -ppp-mod-pppoe \
	-kmod-usb2 -kmod-usb-ohci \
	-opkg -uclient-fetch -libustream-wolfssl -ca-bundle \
	-odhcp6c \
	tcpdump-mini
