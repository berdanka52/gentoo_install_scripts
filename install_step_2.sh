#!/bin/bash
set -x

source /etc/profile

export PS1="(chroot) $PS1"

# Configure Portage
emerge --sync

# Since we are using systemd-boot for the bootloader
echo 'sys-apps/systemd boot' >> /etc/portage/package.use/systemd

emerge --ask app-portage/cpuid2cpuflags
echo "*/* $(cpuid2cpuflags)" > /etc/portage/package.use/00cpu-flags

emerge --ask --verbose --update --deep --newuse @world

# Accept the licenses
echo 'ACCEPT_LICENSE="-* @FREE @BINARY-REDISTRIBUTABLE"' >> /etc/portage/make.conf

echo "This is it for now. Now please configure the timezones and locale, install linux firmware and the kernel.\nAlso do not forget to add CPU flags to make.conf too."
