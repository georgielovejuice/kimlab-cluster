read -rs "s?PVE token secret: "; echo
export PROXMOX_VE_API_TOKEN='terraform@pve!kimlab='"$s"
unset s
