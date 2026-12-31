# QEMU dans un conteneur : rien à installer sur la machine hôte
FROM archlinux:base
RUN pacman -Syu --noconfirm --needed qemu-system-x86 qemu-img qemu-hw-display-virtio-vga qemu-hw-display-virtio-gpu qemu-ui-opengl openssh libisoburn && pacman -Scc --noconfirm
