#!/bin/bash

set -x

DISK="/dev/sda" # Ex: /dev/sda
BOOTLOADER="systemd-boot" # Ex: systemd-boot
PLATFORM="arm64" # Ex: arm64

if [ -z "$DISK" ]; then
	echo "Disk not set"
	exit 1
fi

if [ "$BOOTLOADER" != "systemd-boot" ]; then
	echo "Other bootloaders than systemd-boot are not supported yet"
	exit 1
fi

if [ "$PLATFORM" != "arm64" ]; then
	echo "Platforms other than arm64 are not supported yet"
	exit 1
fi

# Partitioning

(echo 'o'; echo 'Y'; echo 'n'; echo '1'; echo ''; echo '+512M'; echo 'EF00'; echo 'n'; echo '2'; echo ''; echo ''; echo '8300'; echo 'w'; echo 'Y') | gdisk "${DISK}" 

mkfs.vfat -F32 "${DISK}1"
mkfs.ext4 "${DISK}2"

mkdir -p /mnt/gentoo
mount "${DISK}2" /mnt/gentoo
mkdir /mnt/gentoo/boot
mount "${DISK}1" /mnt/gentoo/boot

# Go into the os directory now
cd /mnt/gentoo

# Get the stage 3 (Hardcoded for now)
wget "https://distfiles.gentoo.org/releases/arm64/autobuilds/20261206T234605Z/stage3-arm64-systemd-20261206T234605Z.tar.xz"
tar xpvf stage3-*.tar.xz --xattrs-include='*.*' --numeric-owner

# Select the mirrors
mirrorselect -D -s4 -o >> /mnt/gentoo/etc/portage/make.conf

mkdir -p /mnt/gentoo/etc/portage/repos.conf
cp /mnt/gentoo/usr/share/portage/config/repos.conf /mnt/gentoo/etc/portage/repos.conf/gentoo.conf

# Copy DNS info
cp --dereference /etc/resolv.conf /mnt/gentoo/etc/

# Mounting the filesystems
mount --types proc /proc /mnt/gentoo/proc
mount --rbind /sys /mnt/gentoo/sys
mount --make-rslave /mnt/gentoo/sys
mount --rbind /dev /mnt/gentoo/dev
mount --make-rslave /mnt/gentoo/dev
mount --bind /run /mnt/gentoo/run
mount --make-slave /mnt/gentoo/run

# Ready to chroot

echo "Ready to run chroot! Please chroot into the new OS"
