provider "proxmox" {
  endpoint = "https://10.27.15.10:8006/"
  insecure = true # self-signed PVE cert; only reached over tailnet
}
