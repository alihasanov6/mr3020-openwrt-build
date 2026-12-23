#!/bin/bash

# 1. Включаем USB-хост и драйверы в конфиге ядра ath79/tiny
KCFG="target/linux/ath79/tiny/config-default"
touch "$KCFG"

for opt in \
  "CONFIG_USB=y" \
  "CONFIG_USB_SUPPORT=y" \
  "CONFIG_USB_CHIPIDEA=y" \
  "CONFIG_USB_CHIPIDEA_HOST=y" \
  "CONFIG_USB_EHCI_HCD=y" \
  "CONFIG_USB_EHCI_HCD_PLATFORM=y"
do
  key="${opt%%=*}"
  sed -i "/^${key}=/d; /^# ${key} is not set/d" "$KCFG"
  echo "$opt" >> "$KCFG"
done

# 2. Патчим DTS: 16 МБ флеш + USB host + постоянное питание VBUS на GPIO8
DTS="target/linux/ath79/dts/ar9331_tplink_tl-mr3020-v1.dts"
if [ -f "$DTS" ]; then
  sed -i 's/0x3d0000/0xfd0000/g; s/0x3f0000/0xff0000/g' "$DTS"
  cat <<'EOF' >> "$DTS"

&reg_usb_vbus {
    regulator-always-on;
};

&usb {
    dr_mode = "host";
    vbus-supply = <&reg_usb_vbus>;
    status = "okay";
};

&usb_phy {
    status = "okay";
};
EOF
fi
