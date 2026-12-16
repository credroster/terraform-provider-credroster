resource "credroster_notification_channel" "example" {
  name    = "Leak desk"
  address = "leaks@example.com"
  events  = ["LEAK_REPORTED", "CREDENTIAL_REVOKED_AT_SOURCE"]
}
