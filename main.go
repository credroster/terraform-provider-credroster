package main

import (
	"context"
	"flag"
	"log"

	"github.com/credroster/terraform-provider-credroster/internal/provider"
	"github.com/hashicorp/terraform-plugin-framework/providerserver"
)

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
