data "credroster_issuer" "github" {
  name = "GitHub Actions"
}

resource "credroster_workload_trust" "example" {
  name     = "deploy-from-main"
  issuer   = data.credroster_issuer.github.url
  audience = "credroster"
  identity = "ci-deploy"
  specs    = ["deploy-token"]
  claims = {
    repository = "example-org/app"
    ref        = "refs/heads/main"
  }
  enabled = true
}
