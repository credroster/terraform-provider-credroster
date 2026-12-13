# Notification settings and email channels (Settings -> Notifications in the web app).

# The SMTP password is ephemeral here and write-only on the resource, so it is never written to Terraform state.
# Pass it with TF_VAR_smtp_password, and bump smtp_password_version when it changes.
variable "smtp_password" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "smtp_password_version" {
  type    = number
  default = 1
}

resource "credroster_notification_settings" "this" {
  owner_emails             = true
  smtp_host                = "smtp.example.com"
  smtp_port                = 587
  smtp_security            = "STARTTLS"
  smtp_username            = "credroster"
  smtp_password_wo         = var.smtp_password
  smtp_password_wo_version = var.smtp_password_version
  from_address             = "credroster@example.com"
  from_name                = "Credroster"
}

# Every event, including ones later Credroster versions add.
data "credroster_notification_events" "all" {}

resource "credroster_notification_channel" "security" {
  name    = "Security team"
  address = "security-alerts@example.com"
  events  = data.credroster_notification_events.all.names
}

resource "credroster_notification_channel" "leaks" {
  name    = "Leak desk"
  address = "leaks@example.com"
  events  = ["LEAK_REPORTED", "CREDENTIAL_REVOKED_AT_SOURCE"]
}
