#!/bin/bash
set -x

source /etc/profile

export PS1="(chroot) $PS1"

# Configure Portage
emerge --sync

# Accept the licenses
echo 'ACCEPT_LICENSE="-* @FREE @BINARY-REDISTRIBUTABLE"' >> /etc/portage/make.conf

# Now adding the asahi repository

emerge app-eselect/eselect-repository
eselect repository enable asahi

# Mask Gentoo kernels

echo 'sys-kernel/gentoo-kernel::gentoo' > /etc/portage/package.mask/gentoo_kernel
echo 'sys-kernel/gentoo-kernel-bin::gentoo' >> /etc/portage/package.mask/gentoo_kernel

# Add Mac's video card
echo '*/* VIDEO_CARDS: asahi' > /etc/portage/package.use/VIDEO_CARDS

# Since we are using systemd-boot for the bootloader
echo 'sys-apps/systemd boot' >> /etc/portage/package.use/systemd

emerge app-portage/cpuid2cpuflags
echo "*/* $(cpuid2cpuflags)" > /etc/portage/package.use/00cpu-flags

# Install Asahi-specific components
emerge dev-lang/rust-bin sys-kernel/linux-firmware sys-apps/asahi-meta virtual/dist-kernel:asahi

dracut

asahi-fwupdate
update-m1n1
#emerge --verbose --update --deep --newuse @world

echo "This is it for now. Now please configure the timezones and locale, install linux firmware and the kernel. Do not forget to configure bootctl and efibootmgr"
