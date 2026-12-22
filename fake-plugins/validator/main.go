// A fake validator. It fails for the plugin named "invalid".
package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

func main() {
	name, _, _ := strings.Cut(filepath.Base(os.Args[1]), "_")
	fmt.Println("fake validator ran for", name)
	if name == "invalid" {
		os.Exit(1)
	}
}
