# Installation

## Package Managers

DockHub packages are distributed through the Open Build Service (OBS), providing repository-based installation and package updates.

Choose the instructions for your distribution.

## Fedora 45

Add the DockHub repository:

```bash
sudo dnf config-manager addrepo --from-repofile=https://download.opensuse.org/repositories/home:aaryanvangari/Fedora_45/home:aaryanvangari.repo
```

Install DockHub:

```bash
sudo dnf install dockhub
```

## Ubuntu 26.10

Add the repository:

```bash
echo 'deb http://download.opensuse.org/repositories/home:/aaryanvangari/xUbuntu_26.10/ /' | sudo tee /etc/apt/sources.list.d/home:aaryanvangari.list
```

Import the repository signing key:

```bash
curl -fsSL https://download.opensuse.org/repositories/home:/aaryanvangari/xUbuntu_26.10/Release.key | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/home_aaryanvangari.gpg > /dev/null
```

Update package information and install:

```bash
sudo apt update
sudo apt install dockhub
```

## Debian 13

Add the repository:

```bash
echo 'deb http://download.opensuse.org/repositories/home:/aaryanvangari/Debian_13/ /' | sudo tee /etc/apt/sources.list.d/home:aaryanvangari.list
```

Import the repository signing key:

```bash
curl -fsSL https://download.opensuse.org/repositories/home:aaryanvangari/Debian_13/Release.key | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/home_aaryanvangari.gpg > /dev/null
```

Update package information and install:

```bash
sudo apt update
sudo apt install dockhub
```

## Manual Installation

## Download

Get the latest stable DockHub release from GitHub:

**[Download DockHub — Latest Release](https://github.com/aaryanvangari/dockhub/releases/latest)**

Download the `.deb` package for your system from the latest release assets.

On Debian or Ubuntu-based distributions, install the downloaded package using:

```bash
sudo apt install ./dockhub_*_amd64.deb
```

After installation, open Plasma's widget browser, search for **DockHub**, and add it to your desktop or panel.

If any issue probably restart plasma shell using

```bash
systemctl --user restart plasma-plasmashell
```

## Build from Source

For development builds, see [DEVELOPMENT.md](../DEVELOPMENT.md) for build instructions.

### Requirements

- KDE Plasma 6.
- Qt 6 with QtQuick/QML support.
- C++ build environment and the required Qt/KDE development dependencies for building the native plugin.
- Network connectivity to remote Docker API endpoints when connecting to remote servers.
- Appropriate permissions to access local Docker Unix sockets.
