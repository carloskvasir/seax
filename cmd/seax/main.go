package main

import (
	"os"

	"github.com/kvasir-io/seax/cmd/seax/cli"
)

func main() {
	rootCmd := cli.NewRootCommand()
	if err := rootCmd.Execute(); err != nil {
		os.Exit(1)
	}
}
