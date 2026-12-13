package provider

import (
	"context"
	"os"

	"github.com/credroster/terraform-provider-credroster/internal/client"
	"github.com/hashicorp/terraform-plugin-framework/datasource"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/provider"
	"github.com/hashicorp/terraform-plugin-framework/provider/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	"github.com/hashicorp/terraform-plugin-framework/types"
)

var _ provider.Provider = (*credrosterProvider)(nil)

type credrosterProvider struct {
	version string
}

// New returns the provider constructor the plugin server uses.
func New(version string) func() provider.Provider {
	return func() provider.Provider {
		return &credrosterProvider{version: version}
	}
}

type providerModel struct {
	BaseURL types.String `tfsdk:"base_url"`
	APIKey  types.String `tfsdk:"api_key"`
}

func (p *credrosterProvider) Metadata(_ context.Context, _ provider.MetadataRequest, resp *provider.MetadataResponse) {
	resp.TypeName = "credroster"
	resp.Version = p.version
}

func (p *credrosterProvider) Schema(_ context.Context, _ provider.SchemaRequest, resp *provider.SchemaResponse) {
	resp.Schema = schema.Schema{
		MarkdownDescription: "Manage a Credroster organization's configuration — specs, identities, issuers, sources " +
			"and workload trust — through its versioned admin API (`/api/v1/admin`). Credential values are never " +
			"managed here.",
		Attributes: map[string]schema.Attribute{
			"base_url": schema.StringAttribute{
				Optional: true,
				MarkdownDescription: "Base URL of the Credroster server, e.g. `https://credroster.example.com`. May " +
					"also be set with the `CREDROSTER_BASE_URL` environment variable.",
			},
			"api_key": schema.StringAttribute{
				Optional:  true,
				Sensitive: true,
				MarkdownDescription: "An admin API key (`cat_...`). May also be set with the `CREDROSTER_API_KEY` " +
					"environment variable. The organization is taken from the key.",
			},
		},
	}
}

func (p *credrosterProvider) Configure(ctx context.Context, req provider.ConfigureRequest,
	resp *provider.ConfigureResponse) {
	var cfg providerModel
	resp.Diagnostics.Append(req.Config.Get(ctx, &cfg)...)
	if resp.Diagnostics.HasError() {
		return
	}

	baseURL := os.Getenv("CREDROSTER_BASE_URL")
	if !cfg.BaseURL.IsNull() {
		baseURL = cfg.BaseURL.ValueString()
	}
	apiKey := os.Getenv("CREDROSTER_API_KEY")
	if !cfg.APIKey.IsNull() {
		apiKey = cfg.APIKey.ValueString()
	}

	if baseURL == "" {
		resp.Diagnostics.AddAttributeError(path.Root("base_url"), "Missing base URL",
			"Set the provider's base_url, or the CREDROSTER_BASE_URL environment variable.")
	}
	if apiKey == "" {
		resp.Diagnostics.AddAttributeError(path.Root("api_key"), "Missing API key",
			"Set the provider's api_key, or the CREDROSTER_API_KEY environment variable.")
	}
	if resp.Diagnostics.HasError() {
		return
	}

	c := client.New(baseURL, apiKey)
	resp.ResourceData = c
	resp.DataSourceData = c
}

func (p *credrosterProvider) Resources(_ context.Context) []func() resource.Resource {
	return []func() resource.Resource{
		NewSpecResource,
		NewIdentityResource,
		NewIssuerResource,
		NewWorkloadTrustResource,
		NewSourceResource,
		NewAPIKeySourceResource,
		NewNotificationSettingsResource,
		NewNotificationChannelResource,
		NewAuditSettingsResource,
		NewAuditStreamResource,
	}
}

func (p *credrosterProvider) DataSources(_ context.Context) []func() datasource.DataSource {
	return []func() datasource.DataSource{
		NewIssuerDataSource,
		NewIssuersDataSource,
		NewSourceDataSource,
		NewSourcesDataSource,
		NewNotificationEventsDataSource,
	}
}
