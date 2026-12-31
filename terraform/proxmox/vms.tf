resource "proxmox_virtual_environment_vm" "node" {
  for_each = local.nodes

  name            = "k3s-${each.key}"
  node_name       = "kim-sever"
  vm_id           = each.value.vmid
  pool_id         = "k3s"
  tags            = ["k3s", "terraform"]
  on_boot         = true
  stop_on_destroy = true
  scsi_hardware = "virtio-scsi-single"

  serial_device {}

  vga {
    type = "serial0"
  }

  clone {
    vm_id = 9000
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }
  
  disk {
    datastore_id = "fast-storage"
    interface    = "scsi0"
    size         = 32
    discard      = "on"
    ssd          = true
    iothread     = true
  }

  network_device {
    bridge  = "vmbr0"
    vlan_id = 20
    model   = "virtio"
  }

  initialization {
    datastore_id = "fast-storage"
    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = "10.27.20.1"
      }
    }
    dns {
      servers = ["10.27.20.1"]
    }
    user_account {
      username = "kim"
      keys     = [trimspace(file(pathexpand(var.ssh_public_key_path)))]
    }
  }
}
