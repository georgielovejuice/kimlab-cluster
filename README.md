# kimlab-cluster

![Kubernetes](https://img.shields.io/badge/k3s-v1.37-FFC61C?logo=k3s&logoColor=black)
![Terraform](https://img.shields.io/badge/Terraform-bpg%2Fproxmox-844FBA?logo=terraform&logoColor=white)
![Proxmox](https://img.shields.io/badge/Proxmox-VE_9.2-E57000?logo=proxmox&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white)

A 4-node Kubernetes cluster on my home server. Every VM is built from code, the cluster lives on its own VLAN, and the only way in is a locked-down bastion.

| Part | Status |
|---|---|
| Cloud-init template | **live** |
| 4 VMs as Terraform, no drift | **live** |
| k3s: 1 control plane, 3 workers | **live** |
| Bastion access, least-privilege API token | **live** |

## Topology

```mermaid
flowchart LR
    admin[Admin, remote] -. Tailscale .- pve[Proxmox host<br/>bastion]
    pve -- "hEX: tcp 22, 6443" --> cp1
    subgraph vlan20 [VLAN 20 platform]
        cp1[k3s-cp1<br/>control plane]
        cp1 --- w1[k3s-w1]
        cp1 --- w2[k3s-w2]
        cp1 --- w3[k3s-w3]
    end
```

The cluster can reach the internet but can't open connections into private networks. Network side: [kimlab-network](https://github.com/georgielovejuice/kimlab-network).

## Nodes

| Node | IP | vCPU | RAM | Disk |
|---|---|---|---|---|
| k3s-cp1 | 10.27.20.11 | 2 | 4 GB | 32 GB |
| k3s-w1 | 10.27.20.21 | 2 | 3 GB | 32 GB |
| k3s-w2 | 10.27.20.22 | 2 | 3 GB | 32 GB |
| k3s-w3 | 10.27.20.23 | 2 | 3 GB | 32 GB |

![Proxmox pool](docs/img/01-proxmox-pool.png)

## Security

| Control | How |
|---|---|
| Terraform token | 14 privileges, one pool, one datastore, VLAN 20 only. Can't run commands inside VMs |
| Bastion | Jump user with no shell. Forwards only to node SSH and the k3s API |
| Root SSH | Off on the hypervisor |
| Secrets | Token read at runtime, never on disk. State and kubeconfig git-ignored |
| Template | Checksum verified, unique machine ID and host keys per clone |

## Proof

![kubectl get nodes and pods](docs/img/02-kubectl-nodes-pods.png)

[Terraform](terraform/proxmox/) · [Template script](scripts/create-template.sh) · [Verification](docs/VERIFY.md) · [Log](docs/LOG.md)
