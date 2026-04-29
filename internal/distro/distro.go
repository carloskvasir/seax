package distro

import (
	"bufio"
	"fmt"
	"os"
	"os/exec"
	"runtime"
	"strings"
)

type DistroInfo struct {
	OS             string // "linux", "darwin", "unknown"
	Name           string // "ubuntu", "debian", "arch", "alpine", "macos"
	Version        string
	PackageManager string // "apt", "pacman", "apk", "brew"
	Architecture   string // "amd64", "arm64", etc.
}

// DetectDistro identifies the operating system and Linux distribution
func DetectDistro() (*DistroInfo, error) {
	info := &DistroInfo{
		Architecture: runtime.GOARCH,
	}

	switch runtime.GOOS {
	case "darwin":
		info.OS = "darwin"
		info.Name = "macos"
		info.PackageManager = "brew"

		// Try to get macOS version
		output, err := exec.Command("sw_vers", "-productVersion").Output()
		if err == nil {
			info.Version = strings.TrimSpace(string(output))
		}
		return info, nil

	case "linux":
		info.OS = "linux"
		return detectLinuxDistro(info)

	default:
		info.OS = "unknown"
		return info, fmt.Errorf("unsupported operating system: %s", runtime.GOOS)
	}
}

func detectLinuxDistro(info *DistroInfo) (*DistroInfo, error) {
	// Try /etc/os-release first (modern Linux systems)
	if err := parseOSRelease(info); err == nil {
		return info, nil
	}

	// Fallback to lsb_release command
	output, err := exec.Command("lsb_release", "-si").Output()
	if err == nil {
		distroName := strings.ToLower(strings.TrimSpace(string(output)))
		mapDistroName(info, distroName)
		return info, nil
	}

	// Last resort: check for specific files
	distroChecks := map[string]string{
		"/etc/debian_version": "debian",
		"/etc/redhat-release": "rhel",
		"/etc/arch-release":   "arch",
		"/etc/alpine-release": "alpine",
	}

	for file, distro := range distroChecks {
		if _, err := os.Stat(file); err == nil {
			mapDistroName(info, distro)
			return info, nil
		}
	}

	info.Name = "unknown"
	info.PackageManager = "unknown"
	return info, fmt.Errorf("failed to detect Linux distribution")
}

func parseOSRelease(info *DistroInfo) error {
	file, err := os.Open("/etc/os-release")
	if err != nil {
		return err
	}
	defer file.Close()

	scanner := bufio.NewScanner(file)
	distroID := ""
	version := ""

	for scanner.Scan() {
		line := scanner.Text()
		if strings.HasPrefix(line, "ID=") {
			distroID = strings.ToLower(strings.TrimPrefix(line, "ID="))
			distroID = strings.Trim(distroID, `"`)
		}
		if strings.HasPrefix(line, "VERSION_ID=") {
			version = strings.TrimPrefix(line, "VERSION_ID=")
			version = strings.Trim(version, `"`)
		}
	}

	if distroID != "" {
		info.Version = version
		mapDistroName(info, distroID)
		return nil
	}

	return fmt.Errorf("ID field not found in /etc/os-release")
}

func mapDistroName(info *DistroInfo, distroID string) {
	// Normalize distro names and set package managers
	switch {
	case strings.Contains(distroID, "ubuntu") || strings.Contains(distroID, "debian"):
		info.Name = "debian"
		info.PackageManager = "apt"

	case strings.Contains(distroID, "arch"):
		info.Name = "arch"
		info.PackageManager = "pacman"

	case strings.Contains(distroID, "alpine"):
		info.Name = "alpine"
		info.PackageManager = "apk"

	case strings.Contains(distroID, "fedora") || strings.Contains(distroID, "rhel") || strings.Contains(distroID, "centos"):
		info.Name = "rhel"
		info.PackageManager = "dnf"

	default:
		info.Name = "unknown"
		info.PackageManager = "unknown"
	}
}
