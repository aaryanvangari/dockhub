# KDE Store Description

**DockHub** is a KDE Plasma 6 applet for managing **multiple Docker servers** from a single desktop dashboard. Unlike single-server Docker widgets, DockHub connects to **local Unix sockets, remote HTTP/HTTPS endpoints, socket proxies, and SSH tunnels** — all simultaneously, from one panel.

**Key features:**

- **Multi-server dashboard** — monitor all your Docker hosts side by side. Name them, toggle them, see connection health at a glance.
- **Four connection types** — local rootful/rootless sockets, remote Docker API, socket proxies (via LinuxServer docker-socket-proxy), and SSH tunnels to remote Unix sockets.
- **Real-time container logs** — true streaming with multiplexed stdout/stderr, not polling snapshots. Auto-follow with configurable font size.
- **Full resource visibility** — containers, images, networks, volumes, stacks, and daemon events, each with expandable detail views.
- **Container actions** — start, stop, restart, pause, unpause. Copy IDs, port mappings, volume mappings. Search by name, image, port, or IP.
- **Server overview** — Docker version, architecture, kernel, disk usage, running/stopped counts, and per-container CPU, memory, block I/O, and network I/O.
- **Flexible layouts** — server grid (2-column, 3-column, or icon), compact or comfortable container views, configurable refresh intervals, and toggleable resource pages.
- **Rich tooltips** — Tooltips for all servers for statuses like `running`, `stopped`, `paused`, `restarting`, `failed`
- **Badges** — Configurable up to 3 badges for above statuses
- **Shell Access** — Access your container shell on your favourite terminal emulator
- **Configurable Colors** — Setup your favorite colors for statuses and then some
- **Action buttons** — Almost all actions are supported and then we have `Shell` and `Logs` for more productivity
- **Tags** — Highlight important content using tags in `Images` and `Volumes` pages
- **No extra dependencies** — The native C++ plugin is bundled in the package. Just install the `.deb` and add **DockHub** to your panel.

## Why DockHub native packages?

QML cannot directly open Unix domain sockets. DockHub includes a native C++ bridge that provides local Docker socket support, SSH tunnels, and live log streaming — capabilities that a pure QML widget cannot easily provide.

The native backend handles chunked transfer decoding, persistent streaming connections, and tunnel lifecycle management without relying on external subprocesses.

DockHub provides a unified dashboard for managing multiple Docker servers directly from your KDE Plasma desktop.

**Requirements:**

- KDE Plasma 6
- Qt 6 runtime
- A Docker Engine or compatible Docker API endpoint

## Installation

DockHub packages are distributed through the Open Build Service (OBS), providing repository-based installation and package updates.

Choose the instructions for your distribution.

### Fedora 45

Add the DockHub repository:

```bash
sudo dnf config-manager addrepo --from-repofile=https://download.opensuse.org/repositories/home:aaryanvangari/Fedora_45/home:aaryanvangari.repo
```

Install DockHub:

```bash
sudo dnf install dockhub
```

### Ubuntu 26.10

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

### Debian 13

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

### Other distributions

If your distribution is not listed, you can build DockHub from source. Refer to the GitHub repository for build instructions.

## Docker Permissions

DockHub needs permission to communicate with the Docker Engine.

### Standard Docker Engine

If you receive a permission-denied error when connecting to Docker, add your user to the `docker` group:

```bash
sudo usermod -aG docker $USER
```

Log out and log back in for the changes to take effect.

**Security note:** Membership in the `docker` group grants privileges equivalent to root access. Only add trusted users to this group.

### Rootless Docker

Rootless Docker runs the Docker daemon without root privileges and uses a user-level socket.

If Rootless Docker is installed but its service is not running, enable and start it with:

```bash
systemctl --user enable --now docker
```

The default rootless Docker socket is:

```text
/run/user/{uid}/docker.sock
```

Find your user ID with:

```bash
id -u
```

For example, if your user ID is `1000`, the socket is:

```text
/run/user/1000/docker.sock
```

Make sure DockHub is configured to connect to this socket when using Rootless Docker.

If Rootless Docker is already running, no additional service setup is necessary.

### Starting Standard Docker Engine

If the standard Docker Engine is installed but not running, start and enable it with:

```bash
sudo systemctl enable --now docker
```

This also enables Docker to start automatically when the system boots.
