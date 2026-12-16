resource "credroster_apikey_source" "example" {
  key  = "deploy"
  name = "Deploy service"
  settings = {
    probeUrl = "https://deploy.example.com/probe"
  }
}
