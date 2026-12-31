output "nodes" {
  value = { for k, v in local.nodes : "k3s-${k}" => v.ip }
}
