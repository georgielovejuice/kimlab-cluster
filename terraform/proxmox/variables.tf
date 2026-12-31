variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

locals {
  nodes = {
    cp1 = { vmid = 301, ip = "10.27.20.11", cores = 2, memory = 4096 }
    w1  = { vmid = 302, ip = "10.27.20.21", cores = 2, memory = 3072 }
    w2  = { vmid = 303, ip = "10.27.20.22", cores = 2, memory = 3072 }
    w3  = { vmid = 304, ip = "10.27.20.23", cores = 2, memory = 3072 }
  }
}
