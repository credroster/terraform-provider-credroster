# The token is write-only: it is never stored in Terraform state. Use an ephemeral variable, and bump the version to
# send a new one. Requires Terraform 1.11 or later.
variable "hec_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

resource "credroster_audit_stream" "example" {
  name                    = "Splunk"
  kind                    = "HTTP"
  url                     = "https://splunk.example.com:8088/services/collector/raw"
  header_name             = "Authorization"
  header_value_wo         = "Splunk ${var.hec_token}"
  header_value_wo_version = 1
}
