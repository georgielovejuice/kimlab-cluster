#!/usr/bin/env bash
# Build the Ubuntu 24.04 cloud-init template (VM 9000) on the Proxmox host.
# Run as root on kim-sever. Safe to rerun: exits if VM 9000 exists.
set -euo pipefail

VMID=9000
NAME=ubuntu-2404-tmpl
POOL=k3s
STORAGE=fast-storage
BRIDGE=vmbr0
VLAN=20
WORKDIR=/root/images
IMG=noble-server-cloudimg-amd64.img
BASE=https://cloud-images.ubuntu.com/noble/current

if qm status "$VMID" >/dev/null 2>&1; then
  echo "VM $VMID already exists, nothing to do"
  exit 0
fi

command -v virt-customize >/dev/null || apt-get install -y libguestfs-tools

mkdir -p "$WORKDIR"
cd "$WORKDIR"
wget -q -N "$BASE/$IMG" "$BASE/SHA256SUMS"
sha256sum -c --ignore-missing SHA256SUMS

# guest agent so Proxmox can read the IP and shut down cleanly;
# empty machine-id so every clone gets its own identity and host keys
virt-customize -a "$IMG" --install qemu-guest-agent --truncate /etc/machine-id

qm create "$VMID" --name "$NAME" --pool "$POOL" \
  --memory 2048 --cores 2 --cpu host --ostype l26 \
  --net0 "virtio,bridge=$BRIDGE,tag=$VLAN" \
  --scsihw virtio-scsi-single --agent enabled=1 \
  --serial0 socket --vga serial0

qm set "$VMID" --scsi0 "$STORAGE:0,import-from=$WORKDIR/$IMG,discard=on,ssd=1"
qm set "$VMID" --ide2 "$STORAGE:cloudinit"
qm set "$VMID" --boot order=scsi0
qm template "$VMID"

echo "template $VMID ready"
