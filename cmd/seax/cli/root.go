package cli

import (
	"fmt"

	"github.com/spf13/cobra"
	"github.com/kvasir-io/seax/internal/distro"
)

// NewRootCommand creates and returns the root SEAX command
func NewRootCommand() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "seax",
		Short: "SEAX - Minimal Terminal OS abstraction layer",
		Long: `SEAX is a distro-agnostic terminal operating layer that unifies tooling,
shell UX, and project environments across Linux and macOS.

It provides a single CLI interface for package management, tool versioning,
and secret injection, abstracting away OS differences.`,
		RunE: func(cmd *cobra.Command, args []string) error {
			if len(args) == 0 {
				return cmd.Help()
			}
			return nil
		},
	}

	// Add subcommands
	cmd.AddCommand(NewInstallCommand())
	cmd.AddCommand(NewSyncCommand())
	cmd.AddCommand(NewSSHCommand())
	cmd.AddCommand(NewInfoCommand())

	return cmd
}

// NewInstallCommand creates the 'seax install' command
func NewInstallCommand() *cobra.Command {
	return &cobra.Command{
		Use:   "install <package>",
		Short: "Install a package (distro-agnostic wrapper)",
		Long: `Install a package using the native package manager detected on the system.

Examples:
  seax install docker
  seax install postgresql@14`,
		Args: cobra.ExactArgs(1),
		RunE: func(cmd *cobra.Command, args []string) error {
			packageName := args[0]
			fmt.Printf("Installing package: %s\n", packageName)
			// TODO: Implement distro-aware package installation
			return nil
		},
	}
}

// NewSyncCommand creates the 'seax sync' command
func NewSyncCommand() *cobra.Command {
	return &cobra.Command{
		Use:   "sync",
		Short: "Sync dotfiles and configurations via Git/SSH",
		Long: `Synchronize SEAX configuration, dotfiles, and shell settings across machines.

This command pulls the latest configuration from your Git repository
and applies it to the local SEAX environment.`,
		RunE: func(cmd *cobra.Command, args []string) error {
			fmt.Println("Syncing SEAX configuration...")
			// TODO: Implement sync logic
			return nil
		},
	}
}

// NewSSHCommand creates the 'seax ssh' command
func NewSSHCommand() *cobra.Command {
	return &cobra.Command{
		Use:   "ssh <host>",
		Short: "SSH wrapper with SEAX bootstrap capability",
		Long: `Connect to a remote host via SSH with optional SEAX bootstrap.

This command verifies SSH keys are loaded and can optionally install
SEAX on the remote machine with a single operation.

Examples:
  seax ssh user@example.com
  seax ssh --bootstrap user@example.com`,
		Args: cobra.ExactArgs(1),
		RunE: func(cmd *cobra.Command, args []string) error {
			host := args[0]
			fmt.Printf("Connecting to: %s\n", host)
			// TODO: Implement SSH wrapping and bootstrap logic
			return nil
		},
	}
}

// NewInfoCommand creates the 'seax info' command
func NewInfoCommand() *cobra.Command {
	return &cobra.Command{
		Use:   "info",
		Short: "Display SEAX environment information",
		Long:  `Show details about the current SEAX installation and system environment.`,
		RunE: func(cmd *cobra.Command, args []string) error {
			d, err := distro.DetectDistro()
			if err != nil {
				return err
			}

			fmt.Printf("SEAX Environment Information\n")
			fmt.Printf("=============================\n")
			fmt.Printf("OS Type:      %s\n", d.OS)
			fmt.Printf("Distribution: %s\n", d.Name)
			fmt.Printf("Version:      %s\n", d.Version)
			fmt.Printf("Package Mgr:  %s\n", d.PackageManager)

			return nil
		},
	}
}
