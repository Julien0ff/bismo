#!/usr/bin/env bash
# La clé USB de Bismo (archiso)
iso_name="bismo"
iso_label="BISMO_CLE"
iso_publisher="Bismo"
iso_application="Bismo, essai et installation"
iso_version="$(date +%Y.%m.%d)"
install_dir="arch"
bootmodes=('uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' "${BISMO_NIVEAU:-15}" '-b' '1M')
file_permissions=(["/etc/shadow"]="0:0:400" ["/etc/gshadow"]="0:0:400" ["/etc/sudoers.d/cle"]="0:0:440" ["/usr/bin/bismo-session-cle"]="0:0:755")
