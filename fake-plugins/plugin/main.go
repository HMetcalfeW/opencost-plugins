// A fake plugin. It is copied under several names; "broken" exits before it starts.
package main

import (
	"fmt"
	"os"
	"strings"

	"github.com/hashicorp/go-plugin"
	"github.com/opencost/opencost/core/pkg/model/pb"
	ocplugin "github.com/opencost/opencost/core/pkg/plugin"
)

type source struct{}

func (source) GetCustomCosts(*pb.CustomCostRequest) []*pb.CustomCostResponse {
	return []*pb.CustomCostResponse{{Domain: "fake"}}
}

func main() {
	name := os.Getenv("PLUGIN_NAME")
	if strings.HasPrefix(name, "broken") {
		fmt.Fprintln(os.Stderr, "fake plugin: cannot start")
		os.Exit(1)
	}
	plugin.Serve(&plugin.ServeConfig{
		HandshakeConfig: plugin.HandshakeConfig{ProtocolVersion: 1, MagicCookieKey: "PLUGIN_NAME", MagicCookieValue: name},
		Plugins:         map[string]plugin.Plugin{"CustomCostSource": &ocplugin.CustomCostPlugin{Impl: source{}}},
		GRPCServer:      plugin.DefaultGRPCServer,
	})
}
