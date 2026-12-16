# The password is write-only: it is never stored in Terraform state. Use an ephemeral variable, and bump the version
# to send a new one. Requires Terraform 1.11 or later.
variable "smtp_password" {
  type      = string
  sensitive = true
  ephemeral = true
}

resource "credroster_notification_settings" "example" {
  owner_emails             = true
  smtp_host                = "smtp.example.com"
  smtp_port                = 587
  smtp_security            = "STARTTLS"
  smtp_username            = "credroster"
  smtp_password_wo         = var.smtp_password
  smtp_password_wo_version = 1
  from_address             = "credroster@example.com"
  from_name                = "Credroster"
}
