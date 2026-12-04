#!/bin/bash
# Install KVM/QEMU + libvirt + virt-manager, and give the current user access.
# Safe to re-run: every step is skipped or a no-op if already done.
set -euo pipefail

user="${SUDO_USER:-$USER}"

if ! grep -qE 'vmx|svm' /proc/cpuinfo; then
  echo "CPU virtualization (VT-x/AMD-V) not available: enable it in the BIOS first." >&2
  exit 1
fi

# qemu-desktop: QEMU/KVM for x86 guests with display/audio/USB
# dnsmasq:      DHCP/DNS for libvirt's default NAT network
# edk2-ovmf:    UEFI firmware for guests
# swtpm:        TPM emulator (Windows 11 guests)
# NAT uses libvirt's nftables backend (nftables is already on Omarchy), so iptables-nft isn't needed.
omarchy-pkg-add qemu-desktop libvirt virt-manager dnsmasq edk2-ovmf swtpm

sudo systemctl enable --now libvirtd.service

# Default NAT network: start now and on every boot
if ! sudo virsh net-info default 2>/dev/null | grep -q '^Autostart:.*yes'; then
  sudo virsh net-autostart default
fi
if ! sudo virsh net-info default 2>/dev/null | grep -q '^Active:.*yes'; then
  sudo virsh net-start default
fi

added=0
for group in libvirt kvm; do
  if ! id -nG "$user" | tr ' ' '\n' | grep -qx "$group"; then
    sudo usermod -aG "$group" "$user"
    added=1
  fi
done

if (( added )); then
  echo "Added $user to libvirt and kvm. Log out and back in (or reboot) for the groups to take effect."
fi
echo "Done. Launch Virtual Machine Manager from the app launcher, or run: virt-manager"
