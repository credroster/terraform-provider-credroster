resource "credroster_apikey_source" "deploy" {
  key  = "deploy"
  name = "Deploy service"
}

resource "credroster_spec" "example" {
  key              = "deploy-token"
  name             = "Deploy token"
  source           = credroster_apikey_source.deploy.id
  description      = "The token the deploy pipeline reads."
  allow_unverified = true
}
