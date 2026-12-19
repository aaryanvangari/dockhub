# DockHub

[DockHub](https://dockhub.opensquares.in) is a KDE Plasma applet for managing multiple Docker server instances from a single desktop dashboard. It lets you connect to local and remote Docker daemons, monitor containers, images, networks and volumes, and view Docker events directly from your desktop.

## Screenshots

<p align="center">
  <img src="contents/screenshots/Servers_2_column.png" alt="DockHub - Server Details 2" width="250">
  <img src="contents/screenshots/Servers_Icon_Layout.png" alt="DockHub - Server Icons Layout" width="250">
  <img src="contents/screenshots/Servers_Icon_Layout_Expanded.png" alt="DockHub - Server Icons Layout Expanded" width="250">
  <img src="contents/screenshots/Server_Dashboard.png" alt="DockHub - Servers" width="250">
  <img src="contents/screenshots/Server_Dashboard_Compact.png" alt="DockHub - Servers - Compact" width="250">
  <img src="contents/screenshots/Container_Expanded.png" alt="DockHub - Container Expanded" width="250">
  <img src="contents/screenshots/Image_Expanded.png" alt="DockHub - Image Expanded" width="250">
  <img src="contents/screenshots/Settings_General.png" alt="DockHub - Settings" width="250">
  <img src="contents/screenshots/Settings_Servers.png" alt="DockHub - Settings Servers" width="250">
</p>

## Videos

### Logs Streaming

[Logs_Streaming.mp4](https://github.com/user-attachments/assets/fccd59c2-dfb3-4472-a28a-a299537ed949)

## Features

### Multi-Server Support

- Connect to multiple Docker servers across different hosts.
- Support for local rootful and rootless Docker installations.
- Support for remote Docker API endpoints.
- Support for Docker socket proxies.
- Support for SSH tunnels to remote Docker Unix sockets.
- Give each server a custom name for easy identification.
- Enable or disable individual servers independently.
- Monitor server connection health (online, offline or unreachable).

### Resource Monitoring

- **Containers:** View running and stopped containers with resource statistics, including CPU, memory, block I/O and network I/O.
- **Images:** Inspect Docker images, including labels, environment information and image history.
- **Networks:** View network configurations, IPAM settings and attached containers.
- **Volumes:** Inspect Docker volumes and their associated containers.
- **Events:** Monitor Docker daemon events, including container lifecycle changes and image operations.
- **Stacks:** View Docker compose stacks with container counts and nested container lists.
- **Container Logs:** Stream and view real-time container logs with auto-follow scrolling.

### Container Actions

- Start, stop, restart, pause and unpause containers.
- Force-remove containers (equivalent to `docker rm -f`).
- Stream and view real-time container logs.
- Open an interactive terminal session into a running container via the configured terminal emulator.
- Copy container IDs, names, port mappings and volume mappings to the clipboard.
- Search containers by name, image, port or IP address.

### Dashboard Overview

- View running and stopped container counts for each server.
- Inspect server information, including Docker version, architecture, kernel and operating system.
- View disk usage statistics.
- Monitor server health at a glance.

### Layouts

- Servers list with layouts like `2 Columns`, `3 Columns` and `Icons`.
- Containers can use a modern single-row overview layout or the standard expanded layout.
- Resource detail pages replace inline expand/collapse with dedicated full-screen Flickable views.

### Customization

- Configure the dashboard refresh interval.
- Choose which metrics appear in server overview cards.
- Configure the resource usage statistics refresh interval.
- Configure server layout with options `2 Columns`, `3 Columns` and `Icons`.
- Choose between the standard and modern container layout.
- Toggle detailed metadata rows in container list items.
- Select which resource pages to display, including stacks, images, networks, volumes and events.
- Configure log font size via a slider in the log viewer.
- Configure a custom terminal program for interactive shell access.
- Configure a tooltip auto-refresh interval for server statistics.
- Customize compact badge visibility, font size, and stat slots.
- Customize container status indicator colors (Light/Dark) and usage tag colors.

## Installation

### Package Managers

DockHub packages are distributed through the Open Build Service (OBS), providing repository-based installation and package updates.

Choose the instructions for your distribution.

#### Fedora 45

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

### Manual Installation

#### Download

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

### Build from Source

For development builds, see [DEVELOPMENT.md](./DEVELOPMENT.md) for build instructions.

## Docker Connection Methods

DockHub supports multiple ways to connect to Docker servers.

### 1. Remote Docker API

Connect directly to a Docker Engine API endpoint over HTTP or HTTPS.

Example:

```text
http://192.168.1.100:2375
```

The Docker API must be accessible from the machine running DockHub.

### 2. Docker Socket Proxy

Connect through a Docker socket proxy instead of exposing the complete Docker Engine API.

Example:

```text
http://192.168.1.100:4375
```

A socket proxy can restrict which Docker API operations are accessible to remote clients.

### 3. Local Docker Unix Socket

DockHub supports local Docker installations through their Unix sockets.

**Rootless Docker:**

```text
/run/user/<UID>/docker.sock
```

Example:

```text
/run/user/1000/docker.sock
```

**Rootful Docker:**

```text
/var/run/docker.sock
```

Local Unix socket communication is handled by DockHub's native C++ plugin (`UnixSocketBridge`), which manages HTTP request construction, chunked-transfer decoding, and persistent streaming connections over `QLocalSocket`.

### 4. SSH Tunnel to Remote Docker Socket

Connect to a Docker daemon running on a remote machine through an SSH tunnel. DockHub establishes a local TCP port forwarding tunnel via OpenSSH and exposes the remote Docker Unix socket as a local HTTP endpoint.

To configure this connection type:

- **SSH Host:** Remote machine hostname or IP address.
- **SSH Port:** SSH port (default 22).
- **SSH Username:** Username for authentication.
- **SSH Identity File:** Path to the SSH private key (e.g. `~/.ssh/id_ed25519`).
- **Remote Docker Socket:** Path to the Docker socket on the remote machine (e.g. `/var/run/docker.sock`).

The SSH tunnel is managed by the native C++ component (`SshTunnelManager`), which runs OpenSSH with `BatchMode=yes`, `ExitOnForwardFailure=yes`, and health checks via `ServerAliveInterval`.

### 5. Container Shell Access

DockHub can open an interactive terminal session into a running container from the container list item. It supports all three connection types:

- **Socket connections:** Launches the configured terminal emulator with `docker exec` to enter the container.
- **HTTP proxy connections:** Performs a 403-probe to verify proxy authorization before launching the terminal.
- **SSH tunnel connections:** Establishes the SSH tunnel and launches the terminal emulator with `ssh -t` forwarding the `docker exec` command.

The shell selection command attempts to enter a Bash shell first, falling back to `/bin/bash`, then to `sh`. Users configure the terminal program (defaulting to `konsole`) through the General settings.

## Requirements

- KDE Plasma 6.
- Qt 6 with QtQuick/QML support.
- C++ build environment and the required Qt/KDE development dependencies for building the native plugin.
- Network connectivity to remote Docker API endpoints when connecting to remote servers.
- Appropriate permissions to access local Docker Unix sockets.

## Usage

### Adding a Server

1. Right-click the DockHub applet.
2. Select **Configure DockHub**.
3. Open the **Servers** tab.
4. Click **Add Server**.
5. Configure the server:

   - **Name:** A friendly name for the server (e.g. `Production`, `Development`).
   - **Connection Type:** Select the appropriate connection method.
   - **Host URL / Socket Path:** Enter the Docker API endpoint or local Unix socket path, depending on the selected connection type.
   - **Enabled:** Enable or disable the server.
   - **SSH Configuration** (SSH connections only): SSH host, port, username, identity file, and remote Docker socket path.

6. Save the configuration.

### Connecting to Docker

**Remote Docker API**

- Ensure the Docker API endpoint is accessible from your machine.
- Configure the appropriate HTTP or HTTPS endpoint.
- Ensure firewall rules permit the connection.

**Docker Socket Proxy**

- Configure the socket proxy on the remote Docker host.
- Provide its HTTP or HTTPS endpoint.
- Ensure the proxy allows the Docker API operations required by DockHub.

**Local Docker**

- Ensure Docker is running.
- Select the correct rootful or rootless Unix socket.
- Ensure the user running DockHub has permission to access the socket.

**SSH Tunnel**

- Ensure Docker is running on the remote machine and listening on the configured Unix socket path.
- Ensure the SSH user has permission to access the remote Docker socket.
- Provide a valid SSH identity file if required.
- Ensure the SSH tunnel becomes ready before opening the server.

### Using the Dashboard

- **Server List:** View configured Docker servers, connection status and quick statistics.
- **Container List:** Browse containers and their resource statistics.
- **Resource Pages:** Explore the available Docker resources, including stacks, images, networks, volumes and events.
- **Resource Detail Pages:** Click any resource list item to open a full-screen detail view.
- **Container Actions:** Perform supported container operations directly from the applet.
- **Container Shell Access:** Open an interactive terminal session into a running container from its list item.

## Configuration Options

### General Settings

- **Refresh Dashboard Every:** Configure the dashboard refresh interval.
- **Terminal Program:** The terminal emulator command used for container shell access (default: `konsole`).
- **Refresh Usage Every:** Configure how frequently resource usage statistics are updated.
- **Container Layout:** Choose between `Standard` (expanded) and `Modern` (single-row) container layout.
- **Show Detailed Metadata Row:** Toggle a metadata row (uptime, ports, mounts) in container list items.
- **Large Server Stats Refresh Interval:** Configure how frequently detailed server statistics are updated.
- **Server Layouts:** Choose the layout for the servers list (`Icons`, `2 Columns`, `3 Columns`).
- **Server Overview Refresh Interval:** Configure the refresh interval for server overview information.
- **Show Server Images:** Control whether image information is displayed.
- **Show Server Volumes:** Control whether volume information is displayed.
- **Tooltip Refresh Every:** Configure the tooltip auto-refresh interval for server statistics.
- **Compact Badge:** Toggle and customize the server icon count badge (font size, stat slots).
- **Log Font Size:** Choose the log viewer font size.

### Colors Settings

- **Status Colors:** Customize the Light and Dark theme colors for container statuses (Running, Stopped, Paused, Restarting, Failed).
- **Usage Tag Colors:** Customize the colors for volume/disk "Used" and "Unused" indicators.

### Server Settings

- **Name:** Custom display name for the server.
- **Connection Type:** Select the connection method.
- **Host URL / Socket Path:** Configure the endpoint or Unix socket path.
- **Enabled:** Enable or disable the server.
- **SSH Configuration** (SSH connections only): SSH host, port, username, identity file, and remote Docker socket path.

## Troubleshooting

### Server appears offline or unreachable

- Verify that the Docker daemon is running.
- Check that the configured endpoint or socket path is correct.
- Verify network connectivity to remote servers.
- Check firewall rules and proxy configuration.
- For HTTPS connections, verify the TLS configuration.

### Cannot connect to local Docker

- Check Docker service status:

```bash
systemctl status docker
```

- For rootful Docker, verify the socket exists:

```bash
ls -l /var/run/docker.sock
```

- For rootless Docker, verify the socket exists:

```bash
ls -l "$XDG_RUNTIME_DIR/docker.sock"
```

- Check that the user running DockHub has permission to access the socket.

### Cannot connect through a socket proxy

- Verify that the socket proxy is running.
- Check that the configured endpoint and port are correct.
- Ensure the proxy permits the Docker API operations DockHub requires.
- Check the proxy logs for errors.

### Cannot read container statistics

- Verify that the Docker daemon is responding correctly.
- Check whether the configured connection method permits access to the required API endpoints.
- Inspect Docker daemon and socket proxy logs for errors.

### Empty server list

- Open **Configure DockHub → Servers**.
- Add a server with a valid connection configuration.
- Ensure the server is enabled.
- Refresh the dashboard.

### SSH tunnel does not connect

- Verify the SSH host is reachable and the port is correct.
- Check that the SSH user has permission to access the remote Docker socket.
- Verify the SSH identity file exists and has correct permissions.
- Check that OpenSSH is installed (`ssh -V`).
- Inspect terminal output for SSH errors.

### Check the logs

```bash
journalctl --user -f -o cat _COMM=plasmashell | grep --line-buffered 'DockHub'
```

## License

Copyright (c) Aaryan Vangari

DockHub is licensed under the **GNU General Public License v3.0 or later**.

See [LICENSE](./LICENSE) for the full license text.

## Support and Bug Reports

For bug reports, feature requests and questions, visit the [DockHub GitHub Issues](https://github.com/aaryanvangari/dockhub/issues) page.

## Contributing

Contributions are welcome! Feel free to submit pull requests.

Issues and feature requests can be submitted through GitHub Issues.

See the [Developer Guide](./DEVELOPMENT.md) for development and build instructions.

## Credits

- Original idea and implementation by Aaryan Vangari.
- Built using the KDE Plasma Plasmoid framework.
- Uses QtQuick/QML for the user interface.
- Integrates with the Docker Engine API.

## Links

- [KDE Plasma](https://kde.org/plasma-desktop/)
- [KDE Community](https://community.kde.org/)
- [KDE Store](https://store.kde.org/)
- [DockHub](https://store.kde.org/p/2381533/)
- [Docker Engine API Documentation](https://docs.docker.com/reference/api/engine/)
- [Docker Engine Security](https://docs.docker.com/engine/security/)
- [OpenSSH](https://www.openssh.com/)
