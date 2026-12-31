# Verification

Output captured on 1 Jan 2027.

## Terraform: no drift after apply

```
$ terraform plan
proxmox_virtual_environment_vm.node["w3"]: Refreshing state... [id=304]
proxmox_virtual_environment_vm.node["w1"]: Refreshing state... [id=302]
proxmox_virtual_environment_vm.node["cp1"]: Refreshing state... [id=301]
proxmox_virtual_environment_vm.node["w2"]: Refreshing state... [id=303]

No changes. Your infrastructure matches the configuration.
```

## Nodes reachable through the bastion

```
$ for ip in 11 21 22 23; do ssh kim@10.27.20.$ip 'hostname; df -h / | tail -1; cloud-init status'; done
k3s-cp1
/dev/sda1        30G  2.2G   28G   8% /
status: done
k3s-w1
/dev/sda1        30G  2.2G   28G   8% /
status: done
k3s-w2
/dev/sda1        30G  2.2G   28G   8% /
status: done
k3s-w3
/dev/sda1        30G  2.2G   28G   8% /
status: done
```

## Bastion refuses anything outside the node list

```
$ ssh -J kim-sever root@10.27.15.1
channel 0: open failed: administratively prohibited: open failed
stdio forwarding failed
```

## Cluster

```
$ kubectl get nodes -o wide
NAME      STATUS   ROLES           VERSION        INTERNAL-IP   OS-IMAGE             CONTAINER-RUNTIME
k3s-cp1   Ready    control-plane   v1.37.4+k3s1   10.27.20.11   Ubuntu 24.04.5 LTS   containerd://2.3.8-k3s1
k3s-w1    Ready    <none>          v1.37.4+k3s1   10.27.20.21   Ubuntu 24.04.5 LTS   containerd://2.3.8-k3s1
k3s-w2    Ready    <none>          v1.37.4+k3s1   10.27.20.22   Ubuntu 24.04.5 LTS   containerd://2.3.8-k3s1
k3s-w3    Ready    <none>          v1.37.4+k3s1   10.27.20.23   Ubuntu 24.04.5 LTS   containerd://2.3.8-k3s1
```

## Drain a worker

```
$ kubectl get pods -o wide        # before
whoami-...-2d76r   Running   k3s-w3
whoami-...-qx9wz   Running   k3s-w2
whoami-...-z9rrb   Running   k3s-w1

$ kubectl drain k3s-w1 --ignore-daemonsets --delete-emptydir-data
node/k3s-w1 cordoned
evicting pod default/whoami-7db6bb54db-z9rrb
node/k3s-w1 drained

$ kubectl get pods -o wide        # after
whoami-...-2d76r   Running   k3s-w3
whoami-...-c27xn   Running   k3s-cp1
whoami-...-qx9wz   Running   k3s-w2
```

The Deployment kept 3 replicas while the node was drained.
