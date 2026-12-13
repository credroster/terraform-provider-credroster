# Releasing the provider

Releases go to the [Terraform Registry](https://registry.terraform.io) as `credroster/credroster`. The Registry
installs a version from a GitHub release in this repository, and checks it against a GPG key registered for the
`credroster` namespace.

## What a release holds

`.github/workflows/release.yaml` runs when a tag `vX.Y.Z` is pushed. It tests the provider at that tag, then GoReleaser
(`.goreleaser.yaml`) builds and creates the GitHub release with:

| File | What it is |
|---|---|
| `terraform-provider-credroster_<version>_<os>_<arch>.zip` | The provider for Linux, macOS, Windows and FreeBSD on amd64, arm64, arm and 386 (13 platforms) |
| `terraform-provider-credroster_<version>_SHA256SUMS` | SHA-256 of every zip and of the manifest |
| `terraform-provider-credroster_<version>_SHA256SUMS.sig` | A detached GPG signature of the checksums, with the Registry's key |
| `terraform-provider-credroster_<version>_manifest.json` | `terraform-registry-manifest.json`: the plugin protocol (6.0) |

The workflow also records a build provenance attestation for every zip (Sigstore, keyless: the workflow's GitHub
identity, as the CLI's releases have).

## One-time setup

The provider was first published in December 2026 under the namespace of the organization this project started in.
The Registry ties a namespace to a GitHub organization, so moving to the `credroster` organization means doing all
three steps below again for `credroster`, with a new key, and then publishing a release. That is not done yet: until
it is, [`credroster/credroster`](https://registry.terraform.io/providers/credroster/credroster/latest) does not
resolve. The steps also serve for replacing the key later. They need people with access to the `credroster`
organization; none of it is in this repository.

### 1. A signing key

Make an RSA 4096 key for releases only, with a passphrase, on a machine you trust:

```bash
gpg --full-generate-key        # RSA and RSA, 4096 bits; name "Sealmason", email releases@credroster.io
gpg --list-secret-keys --keyid-format long
gpg --armor --export <key id> > credroster-provider-signing.pub.asc
gpg --armor --export-secret-keys <key id> > credroster-provider-signing.key.asc
```

Keep the private key and its passphrase in the team's password manager, and delete the exported private key file
afterwards. Every release is signed with this key; losing it means registering a new one.

### 2. The repository's secrets

```bash
gh secret set GPG_PRIVATE_KEY -R credroster/terraform-provider-credroster < credroster-provider-signing.key.asc
gh secret set PASSPHRASE -R credroster/terraform-provider-credroster
```

They are not managed with Terraform: a `github_actions_secret` would keep the private key in the Terraform state.

### 3. The Terraform Registry

The `credroster` namespace belongs to an HCP Terraform organization (Registry → Public namespaces):

1. Sign in to the Registry and to HCP Terraform with a GitHub account that owns `credroster`. Allow the Terraform
   Registry OAuth app for the organization, and install the **Terraform Cloud** GitHub App on `credroster` with
   access to this repository. If a page does not show the organization at first, reload it.
2. Add `credroster-provider-signing.pub.asc` as the namespace's GPG key.
3. Publish needs a finished release on GitHub first (`vX.Y.Z`, not a draft). Then **Publish → Provider**, repository
   `credroster/terraform-provider-credroster`, category **Security & Authentication**. Later releases are picked up
   on their own.

## Releasing

1. Make sure `main` is green, and the docs and examples match the release.
2. Tag and push:

   ```bash
   git tag v0.1.0
   git push origin v0.1.0
   ```

3. The workflow creates the release. Add release notes on its GitHub page.
4. Within a few minutes the version is on the Registry. Check it there, then with a configuration that pins it:

   ```hcl
   terraform {
     required_providers {
       credroster = {
         source  = "credroster/credroster"
         version = "0.1.0"
       }
     }
   }
   ```

   `terraform init` should report it as *self-signed* with the key's id, not *unauthenticated*.

## Checking a release by hand

```bash
gpg --import credroster-provider-signing.pub.asc
gpg --verify terraform-provider-credroster_0.1.0_SHA256SUMS.sig terraform-provider-credroster_0.1.0_SHA256SUMS
sha256sum --ignore-missing -c terraform-provider-credroster_0.1.0_SHA256SUMS
gh attestation verify terraform-provider-credroster_0.1.0_linux_amd64.zip -R credroster/terraform-provider-credroster
```

## Trying a release build locally

```bash
mise exec -- goreleaser check
GPG_FINGERPRINT=<a local key> mise exec -- goreleaser release --snapshot --clean   # into dist/, nothing uploaded
```
