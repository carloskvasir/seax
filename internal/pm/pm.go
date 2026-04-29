package pm

import (
	"fmt"
	"os/exec"

	"github.com/kvasir-io/seax/internal/distro"
)

// PackageManager defines the interface for distro-specific package managers
type PackageManager interface {
	Install(packageName string) error
	Uninstall(packageName string) error
	Update() error
	Search(packageName string) error
}

// NewPackageManager returns an appropriate PackageManager instance for the detected distro
func NewPackageManager() (PackageManager, error) {
	info, err := distro.DetectDistro()
	if err != nil {
		return nil, err
	}

	switch info.PackageManager {
	case "apt":
		return &AptManager{}, nil
	case "pacman":
		return &PacmanManager{}, nil
	case "apk":
		return &ApkManager{}, nil
	case "dnf":
		return &DnfManager{}, nil
	case "brew":
		return &BrewManager{}, nil
	default:
		return nil, fmt.Errorf("unsupported package manager: %s", info.PackageManager)
	}
}

// --- Apt-based systems (Debian, Ubuntu) ---

type AptManager struct{}

func (a *AptManager) Install(packageName string) error {
	cmd := exec.Command("sudo", "apt-get", "install", "-y", packageName)
	return cmd.Run()
}

func (a *AptManager) Uninstall(packageName string) error {
	cmd := exec.Command("sudo", "apt-get", "remove", "-y", packageName)
	return cmd.Run()
}

func (a *AptManager) Update() error {
	cmd := exec.Command("sudo", "apt-get", "update")
	return cmd.Run()
}

func (a *AptManager) Search(packageName string) error {
	cmd := exec.Command("apt-cache", "search", packageName)
	return cmd.Run()
}

// --- Pacman (Arch Linux) ---

type PacmanManager struct{}

func (p *PacmanManager) Install(packageName string) error {
	cmd := exec.Command("sudo", "pacman", "-Sy", "--noconfirm", packageName)
	return cmd.Run()
}

func (p *PacmanManager) Uninstall(packageName string) error {
	cmd := exec.Command("sudo", "pacman", "-R", "--noconfirm", packageName)
	return cmd.Run()
}

func (p *PacmanManager) Update() error {
	cmd := exec.Command("sudo", "pacman", "-Syu", "--noconfirm")
	return cmd.Run()
}

func (p *PacmanManager) Search(packageName string) error {
	cmd := exec.Command("pacman", "-Ss", packageName)
	return cmd.Run()
}

// --- APK (Alpine Linux) ---

type ApkManager struct{}

func (a *ApkManager) Install(packageName string) error {
	cmd := exec.Command("sudo", "apk", "add", "--no-cache", packageName)
	return cmd.Run()
}

func (a *ApkManager) Uninstall(packageName string) error {
	cmd := exec.Command("sudo", "apk", "del", packageName)
	return cmd.Run()
}

func (a *ApkManager) Update() error {
	cmd := exec.Command("sudo", "apk", "update")
	return cmd.Run()
}

func (a *ApkManager) Search(packageName string) error {
	cmd := exec.Command("apk", "search", packageName)
	return cmd.Run()
}

// --- DNF (Fedora, RHEL, CentOS) ---

type DnfManager struct{}

func (d *DnfManager) Install(packageName string) error {
	cmd := exec.Command("sudo", "dnf", "install", "-y", packageName)
	return cmd.Run()
}

func (d *DnfManager) Uninstall(packageName string) error {
	cmd := exec.Command("sudo", "dnf", "remove", "-y", packageName)
	return cmd.Run()
}

func (d *DnfManager) Update() error {
	cmd := exec.Command("sudo", "dnf", "upgrade", "-y")
	return cmd.Run()
}

func (d *DnfManager) Search(packageName string) error {
	cmd := exec.Command("dnf", "search", packageName)
	return cmd.Run()
}

// --- Brew (macOS) ---

type BrewManager struct{}

func (b *BrewManager) Install(packageName string) error {
	cmd := exec.Command("brew", "install", packageName)
	return cmd.Run()
}

func (b *BrewManager) Uninstall(packageName string) error {
	cmd := exec.Command("brew", "uninstall", packageName)
	return cmd.Run()
}

func (b *BrewManager) Update() error {
	cmd := exec.Command("brew", "update")
	return cmd.Run()
}

func (b *BrewManager) Search(packageName string) error {
	cmd := exec.Command("brew", "search", packageName)
	return cmd.Run()
}
