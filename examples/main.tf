# A minimal configuration using the Credroster provider via dev_overrides (see ../README.md). With dev_overrides you do
# not run `terraform init`; set CREDROSTER_BASE_URL and CREDROSTER_API_KEY, then `terraform plan` / `apply`.
terraform {
  required_providers {
    credroster = {
      source = "credroster/credroster"
    }
  }
}

provider "credroster" {
  # base_url = "http://localhost:9091"   # or CREDROSTER_BASE_URL
  # api_key  = "cat_..."                 # or CREDROSTER_API_KEY (an admin API key)
}

# Reference the built-in, read-only GitHub Actions issuer by name (don't hardcode its URL).
data "credroster_issuer" "github" {
  name = "GitHub Actions"
}

# A trust policy for GitHub Actions, using the data source's derived URL.
resource "credroster_workload_trust" "from_github" {
  name     = "deploy-from-github"
  issuer   = data.credroster_issuer.github.url
  audience = "credroster"
  identity = credroster_identity.ci_deploy.name
  specs    = [credroster_spec.deploy_token.key]
  claims = {
    repository = "example-org/app"
    ref        = "refs/heads/main"
  }
}

# A named API-key source (apikey:deploy), fully managed.
resource "credroster_apikey_source" "deploy" {
  key  = "deploy"
  name = "Deploy service"
  settings = {
    probeUrl = "https://deploy.example.com/probe"
  }
}

# Configure a built-in (pre-packaged) source — here GitHub Enterprise's base URL. Destroying this resets the config;
# it does not remove the github source.
resource "credroster_source" "github" {
  id       = "github"
  base_url = "https://github.example.com"
}

resource "credroster_spec" "deploy_token" {
  key              = "deploy-token"
  name             = "Deploy token"
  source           = credroster_apikey_source.deploy.id
  description      = "The token the deploy pipeline reads."
  allow_unverified = true
}

resource "credroster_identity" "ci_deploy" {
  name = "ci-deploy"
}

resource "credroster_issuer" "company_gitlab" {
  name    = "Company GitLab"
  family  = "gitlab"
  address = "https://gitlab.example.com"
}

resource "credroster_workload_trust" "from_main" {
  name     = "deploy-from-main"
  issuer   = credroster_issuer.company_gitlab.url # referenced by URL
  audience = "credroster"
  identity = credroster_identity.ci_deploy.name # referenced by name
  specs    = [credroster_spec.deploy_token.key] # referenced by key
  claims = {
    project_path = "team/service"
  }
  enabled = true
}
