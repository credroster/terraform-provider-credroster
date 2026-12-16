terraform {
  required_providers {
    credroster = {
      source  = "credroster/credroster"
      version = "~> 0.1"
    }
  }
}

# Set CREDROSTER_BASE_URL and CREDROSTER_API_KEY in the environment rather than writing the key here.
provider "credroster" {
  base_url = "https://credroster.example.com"
}
