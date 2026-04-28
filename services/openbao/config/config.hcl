ui           = true
log_level    = "info"
cluster_name = "homelab"

storage "file" {
  path = "/openbao/data"
}

listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = true   # flip to false and provide tls_cert_file/tls_key_file for HTTPS
}
