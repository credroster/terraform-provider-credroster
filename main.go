package main

import (
	"context"
	"flag"
	"log"

	"github.com/credroster/terraform-provider-credroster/internal/provider"
	"github.com/hashicorp/terraform-plugin-framework/providerserver"
)

// The Registry's documentation pages (docs/index.md, docs/resources, docs/data-sources) are generated from the
// provider's schema and the files in examples/ and templates/. Run `go generate ./...` after changing either.
//go:generate go run github.com/hashicorp/terraform-plugin-docs/cmd/tfplugindocs@v0.25.0 generate --provider-name credroster

// version is set at build time by the release tooling; "dev" for local builds used via dev_overrides.
var version = "dev"

func main() {
	var debug bool
	flag.BoolVar(&debug, "debug", false, "run with support for debuggers like delve")
	flag.Parse()

	// The provider address: <host>/<namespace>/<type>. The type is "credroster" (the binary is terraform-provider-
	// credroster), so configurations reference it as source = "credroster/credroster".
	err := providerserver.Serve(context.Background(), provider.New(version), providerserver.ServeOpts{
		Address: "registry.terraform.io/credroster/credroster",
		Debug:   debug,
	})
	if err != nil {
		log.Fatal(err.Error())
	}
}
