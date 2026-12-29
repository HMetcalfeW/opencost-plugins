// A fake plugin. It is copied under several names: "broken" exits before it starts, "stuck" never
// gets as far as serving, and "crashing" exits while it answers. The others work.
package main

import (
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/hashicorp/go-plugin"
	"github.com/opencost/opencost/core/pkg/model/pb"
	ocplugin "github.com/opencost/opencost/core/pkg/plugin"
)

type source struct{}

func (source) GetCustomCosts(*pb.CustomCostRequest) []*pb.CustomCostResponse {
	if os.Getenv("PLUGIN_NAME") == "crashing" {
		os.Exit(1)
	}
	return []*pb.CustomCostResponse{{Domain: "fake"}}
}

func main() {
	name := os.Getenv("PLUGIN_NAME")
	if strings.HasPrefix(name, "broken") {
		fmt.Fprintln(os.Stderr, "fake plugin: cannot start")
		os.Exit(1)
	}
	if name == "stuck" {
		time.Sleep(time.Hour)
	}
	plugin.Serve(&plugin.ServeConfig{
		HandshakeConfig: plugin.HandshakeConfig{ProtocolVersion: 1, MagicCookieKey: "PLUGIN_NAME", MagicCookieValue: name},
		Plugins:         map[string]plugin.Plugin{"CustomCostSource": &ocplugin.CustomCostPlugin{Impl: source{}}},
		GRPCServer:      plugin.DefaultGRPCServer,
	})
}
