# Configures the built-in GitHub source. Destroying this resets its configuration; it does not remove the source.
resource "credroster_source" "example" {
  id       = "github"
  base_url = "https://github.example.com"
}
