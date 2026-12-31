# LOG

kim-sever, PVE 9.2.10. Newest last.

## 2026-12-31

- pre-check: no terraform user/role, pool salab only. RAM 31Gi, 24Gi avail. fast-storage lvmthin ~350 GiB free. VMIDs in use 200 202 203, LXC 100-110.
- 3.1 user terraform@pve (no password, token only).
- 3.1 role TerraformK3s: VM.Allocate VM.Audit VM.Clone VM.Config.{CDROM,CPU,Cloudinit,Disk,HWType,Memory,Network,Options} VM.PowerMgmt VM.GuestAgent.Audit Pool.Audit. Dropped Backup, Console, Snapshot*, Migrate, Replicate, GuestAgent.{FileRead,FileWrite,FileSystemMgmt,Unrestricted}. Sys.Audit left out, add only on 403.
- 3.1 pool k3s.
- 3.1 ACL: /pool/k3s TerraformK3s, /storage/fast-storage PVEDatastoreUser, /sdn/zones/localnetwork/vmbr0/20 PVESDNUser.
- 3.1 token terraform@pve!kimlab, privsep 0. Secret in password manager only.
- 3.1 verify via API (read -rs, set +H): /pools = k3s only, /nodes/kim-sever/qemu = [], /access/users = []. OK.

## 2027-01-01

- 3.2 image noble-server-cloudimg-amd64.img in /root/images, sha256sum -c OK.
- 3.2 virt-customize: install qemu-guest-agent, truncate /etc/machine-id. Warning "random seed could not be set", harmless.
- 3.2 qm create 9000 ubuntu-2404-tmpl, pool k3s, 2c/2G, cpu host, virtio vmbr0 tag=20, virtio-scsi-single, agent=1, serial0.
- 3.2 scsi0 import to fast-storage (3.5G, discard, ssd), ide2 cloudinit, boot scsi0. qm template 9000 OK (base-9000-disk-0).
- 3.2 test clone 9100: /root/kim.pub missing at first, copied, cloud-init set (kim, key only, 10.27.20.99/24 gw+dns 10.27.20.1).
- 3.2 test via guest agent: IP 10.27.20.99 OK, ping gw OK, ping 1.1.1.1 OK, cloud-init status done (exit 2 = recoverable warnings, check --long). Console password login refused, expected (key only).
- 3.2 issue: no path from family/tailnet to VLAN 20. kim-sever routes 10.27.20.0/24 via 10.27.15.1 (T626Pro, no route). Mac default via utun9 (tailnet), nobody advertises 10.27.20.0/24.
- 3.2 temp route on kim-sever: ip route add 10.27.20.0/24 via 10.27.15.2 (not persistent). ping 10.27.20.99 still 100% loss.
- 3.2 cause: hEX forward chain has no accept for FAMILY -> PLATFORM, falls to "fwd: drop everything else". By design (Phase A). Needs admin rule before fwd_drop.
- 3.2 remote-change boundary: additive accept rules in hEX forward chain OK over tailnet (mgmt path is input chain). Bridge, VLAN, input, NAT still wait for home + ether5.
- 3.2 kimlab-network: address list PLATFORM_ADMIN (10.27.15.10 kim-sever, 10.27.15.14 CT103), fwd accept FAMILY -> PLATFORM from PLATFORM_ADMIN tcp 22,6443 + icmp, place_before fwd_drop (*F). plan 4 add / 0 / 0, applied over tailnet.
- 3.2 kim-sever ping 10.27.20.99 OK, ttl 63 (one hop via hEX).
- 3.2 kim-sever /etc/network/interfaces vmbr0: post-up route 10.27.20.0/24 via 10.27.15.2. Not reloaded remotely. Test with reboot at home.
- 3.2 bastion: user jump on kim-sever, shell nologin, key = Mac pubkey. /etc/ssh/sshd_config.d/jump.conf: Match User jump, AllowTcpForwarding local, PermitOpen node IPs :22 (+ cp1 :6443, test .99:22), PermitTTY no, ForceCommand nologin. Root SSH stays off.
- 3.2 bug: file saved as jump.con (no f) + nano jump.conf.save, sshd ignored it (sshd -T showed permitopen any). Renamed, removed .save, reload. sshd -T now shows the restrictions. Lesson: check with sshd -T -C user=jump,... after every sshd change.
- 3.2 Mac ~/.ssh/config: Host kim-sever (User jump), Host 10.27.20.* ProxyJump kim-sever. ssh k3s-test OK.
- 3.2 VM 9100 cloud-init: done, extended_status degraded only because Proxmox writes 'user' (string, deprecated 22.2). errors: []. Harmless. / at 92% of 2.35G, expected (template disk 3.5G, Terraform resizes).
- 3.2 VM 9100 destroyed.
- 3.3 terraform/proxmox (bpg/proxmox 0.126.0): 4 VMs from template 9000, for_each over locals.nodes. cp1 301 .11 2c/4G, w1-w3 302-304 .21-.23 2c/3G, 32G disk fast-storage, vmbr0 tag 20, pool k3s, on_boot, cloud-init user kim key only.
- 3.3 first plan had scsi_hardware virtio-scsi-pci (provider default, not template value), iothread ignored there. Set virtio-scsi-single + serial_device + vga serial0 explicitly. Lesson: anything not in the resource gets the provider default.
- 3.3 apply OK over tailnet, no 403 (Sys.Audit still not needed). Second plan: No changes.
- 3.3 ssh via bastion to all 4: hostnames k3s-cp1/w1/w2/w3, / 30G (8% used), cloud-init done. Unique host key per node (machine-id truncate worked).
- 4 k3s by hand (Ansible next): server on cp1 (--node-ip 10.27.20.11), agents w1-w3 via K3S_URL https://10.27.20.11:6443 + token piped from cp1, not shown. k3s v1.37.4+k3s1, containerd 2.3.8.
- 4 kubectl get nodes: 4 Ready, internal IPs .11 .21 .22 .23. kube-system all Running/Completed (traefik helm-install 2 restarts while CRDs land, normal). svclb-traefik 1 per node.
- 5 kubectl on Mac: kubeconfig ~/.kube/kimlab.yaml (600, not in repo), tunnel ssh -N -L 6443:10.27.20.11:6443 kim-sever.
- 5 whoami deployment, 3 replicas on w1 w2 w3, Service ClusterIP 10.43.193.43. curl loop from cp1 rotates across all 3.
- 5 drain k3s-w1: cordoned, pod evicted, replacement scheduled on k3s-cp1 (control plane not tainted in k3s). uncordon: pods do not move back (no automatic rebalance).
- 5 open: curl loop was stopped before the drain, so failed-request count during drain not measured yet. Redo with loop running.
- 5 todo: taint cp1 (NoSchedule) so workloads stay on workers; readiness probe + PDB minAvailable 2 for zero-downtime drain.
