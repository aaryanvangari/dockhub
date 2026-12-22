# Development Guide

This guide is for developers who want to contribute to DockHub, add new features, understand the codebase, and set up a development environment.

## Project Structure

```
dockhub/
├── contents/
│   ├── config/
│   │   ├── config.qml          # Configuration page entry point
│   │   ├── main.xml            # KCFG configuration schema
│   │   └── translations/        # Translation files
│   ├── ui/
│   │   ├── main.qml            # Main applet widget (composition root)
│   │   ├── DockerApi.js        # Docker API wrapper functions
│   │   ├── DockerLogParser.js  # Docker multiplexed log stream parser
│   │   ├── shared/
│   │   │   └── Strings.qml     # Shared translations and utility functions
│   │   ├── components/         # Reusable UI components
│   │   │   ├── Compact.qml             # Server icon count badge
│   │   │   ├── DetailScrollBar.qml     # Auto-hiding scrollbar
│   │   │   ├── ImageDetail.qml         # Full image detail page
│   │   │   ├── NetworkDetail.qml       # Full network detail page
│   │   │   ├── PaginationControl.qml   # Pagination widget
│   │   │   ├── StackDetail.qml         # Full stack detail page
│   │   │   ├── Tag.qml                 # Generic rounded badge
│   │   │   ├── Tooltip.qml             # Server statistics tooltip
│   │   │   ├── UsageTag.qml            # Used/Unused indicator
│   │   │   ├── VolumeDetail.qml        # Full volume detail page
│   │   │   ├── ContainerListItemModern.qml # Modern single-row container layout
│   │   │   └── config/
│   │   │       ├── ConfigColors.qml    # Color customization page
│   │   │       ├── ConfigGeneral.qml   # General settings page
│   │   │       └── ConfigServers.qml   # Server configuration page
│   └── ui/main.qml       # Main plasmoid layout
├── src/
│   ├── CMakeLists.txt    # Native QML module build
│   ├── UnixSocketBridge.h/.cpp    # Local Unix socket bridge
│   ├── SshTunnelManager.h/.cpp    # SSH tunnel manager
│   ├── ContainerShellLauncher.h/.cpp  # Container shell launcher
│   └── DockerClient.h/.cpp          # Remote HTTP client
├── LICENSE
├── metadata.json         # KDE Plasma applet metadata
└── README.md
```

## Building from Source

### Prerequisites

- **KDE Plasma 6** (plasmashell running)
- **Qt 6** with QtQuick/QML support
- **Qt 6 QML Module tools** (qmake, qmlimportscanner)
- **KDE Plasma SDK** (`plasma-sdk` or `kde-plasma-sdk`)
- **CMake ≥ 3.20**
- **C++17** compatible compiler (gcc 11+, clang 14+, MSVC 19.28+)
- **Docker Engine** (for local testing)
- **OpenSSH** (for SSH tunnel connections, optional for local dev)

### Build Commands

```bash
# Install KDE Plasma 6 development tools
# Debian/Ubuntu:
sudo apt install plasma-sdk cmake extra-cmake-modules \
  qt6-base-dev qt6-qml-tools qt6-declarative-dev \
  qt6-tools-dev libqt6charts6-dev

# Fedora:
sudo dnf install plasma-sdk cmake extra-cmake-modules \
  qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qttools-devel \
  qt6-qtcharts-devel

# macOS (Homebrew):
brew install plasma-sdk cmake qt@6

# Build using the project's script (recommended):
./build-dockhub.sh

# Or build manually with cmake:
mkdir build && cd build
cmake ..
make -j$(nproc)
sudo make install

# Or install directly from source directory:
plasma6-sdk install --install-from-directory .
```

The project uses `qt6_add_qml_module()` in CMakeLists.txt to build the native QML module `OpenSquares.DockHub`. The module exports three QML types:

- `UnixSocketBridge` — local Unix socket communication
- `SshTunnelManager` — SSH tunnel management
- `ContainerShellLauncher` — interactive container shell access

### Installing the Plasmoid

After building, the plasmoid is installed to the Plasma applet directory:

```bash
# Check where Plasma stores applets:
echo $PLASMA_PLASMA_APPLET_DIR

# Or find it:
kde-buildenv kde-buildenv --prefix
```

To add to your desktop:

1. Right-click the desktop → **Add Widgets**
2. Search for **DockHub**
3. Add to desktop or panel

## Docker Connection Methods

DockHub supports multiple ways to connect to Docker servers from the applet.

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

## Installation

### From KDE Store

1. Open Discover or visit the KDE Store.
2. Search for **[DockHub](https://store.kde.org/p/2381533/)**.
3. Select DockHub and install it.

### From Source

1. Clone the repository:

```bash
git clone https://github.com/aaryanvangari/dockhub.git
cd dockhub
```

2. Follow the build instructions above.

DockHub includes a native C++ QML plugin for local Unix socket communication. Make sure the native component is built and installed along with the plasmoid.

### Manual Installation

For installations that include the native plugin, follow the developer documentation to build and install the required components.

Copying only the `contents` directory is not sufficient when the native plugin has not already been installed.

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

## Architecture

DockHub uses a layered architecture with four distinct tiers:

1. **Presentation Layer** — QML UI components
2. **JavaScript API Layer** — DockerApi.js and DockerLogParser.js
3. **C++ Communication Layer** — UnixSocketBridge, SshTunnelManager, and ContainerShellLauncher
4. **Docker Engine API Layer** — Docker HTTP API and Unix sockets

### Layer 1 — QML Presentation Layer

Location: `contents/ui/components/`

Responsibilities:

- Display Docker servers, containers, images, networks, volumes, stacks, and events.
- Display container status and resource statistics (CPU, memory, block I/O, network I/O).
- Handle user interactions (click, expand/collapse, log streaming, container actions).
- Display server configuration and settings.
- Manage real-time log viewing with auto-follow scrolling.
- Provide full-page detail navigation for resources (replacing inline expand/collapse).
- Render compact server badges and floating tooltips.

#### New Component Layer

The recent update introduced a layer of reusable visual primitives:

| Component               | Purpose                                                             |
| ----------------------- | ------------------------------------------------------------------- |
| `Tag.qml`               | Generic rounded badge (text, foreground/background color)           |
| `UsageTag.qml`          | Extends `Tag` — shows "Used"/"Unused" with configurable colors      |
| `Compact.qml`           | Server icon count badge overlay in the plasmoid title bar           |
| `Tooltip.qml`           | Floating tooltip showing server status counts                       |
| `DetailScrollBar.qml`   | Auto-hiding scrollbar with 700ms fade-out animation                 |
| `PaginationControl.qml` | Full-featured pagination widget (first/prev/next/last, page window) |

#### Detail Navigation

Resource list items (ImageListItem, NetworkListItem, StackListItem, VolumeListItem) now emit a `clicked()` signal instead of rendering inline detail. The parent `ResourceItemsPage` routes clicks to dedicated detail Flickable components (`ImageDetail`, `NetworkDetail`, `StackDetail`, `VolumeDetail`), each a self-contained Flickable with collapsible sections. The old `ContainerListItem` was refactored to delegate detail presentation to the controller, while `ContainerListItemModern.qml` provides a single-row compact container overview.

Key UI Components:

- **DashboardController** — Central backend managing all data fetching, caching, stats polling, log streaming, search filtering, detail navigation, tooltip data, and compact badge rendering.
- **ServerListItem / ServerOverviewMetric / ServerMetric / ContainerSummaryMetric** — Server display widgets.
- **ContainerListItem / ContainerListItemModern / ContainerDetail / ContainerLogsPage** — Container display, modern layout, detail pages, and log streaming.
- **ImageListItem / ImageDetail / NetworkListItem / NetworkDetail / VolumeListItem / VolumeDetail / StackListItem / StackDetail** — Resource list items and their full-page detail pages.
- **LegendCard / ServerLegend / DisclosureHeader / EventListItem** — Helper and overview widgets.
- **ResourceItemsPage** — Paginated resource list with detail navigation and pagination control.
- **ConfigGeneral / ConfigColors / ConfigServers** — Configuration pages shared with the Plasma config model.

QML must not implement Docker HTTP communication directly.

### Layer 2 — JavaScript API Layer

Location: `contents/ui/`

#### `DockerApi.js`

A JavaScript API wrapper over the C++ `DockerClient` component, providing a QML-friendly interface for Docker Engine interactions.

Responsibilities:

- Route requests to the correct connection type (local Unix socket vs. remote HTTP).
- Generate unique request IDs and stream IDs for traceability.
- Build and dispatch all Docker Engine API calls (containers, images, networks, volumes, events, logs, stats).
- Manage WebSocket-style log streaming with multiplexed stdout/stderr support.
- Handle four C++ error categories: connection, request, HTTP, and timeout.

Exposed API Functions:

- `ping()`, `version()`, `info()`, `diskUsage()` — Server info queries.
- `containers()`, `inspectContainer()`, `startContainer()`, `stopContainer()`, `restartContainer()`, `pauseContainer()`, `unpauseContainer()`, `removeContainer()` — Container lifecycle.
- `containerStats()`, `containerLogs()`, `streamContainerLogs()`, `stopContainerLogs()` — Resource usage and log access.
- `images()`, `inspectImage()`, `imageHistory()`, `removeImage()` — Image management.
- `networks()`, `inspectNetwork()`, `volumes()`, `inspectVolume()` — Network and volume queries.
- `events()` — Daemon event subscription.

**Note:** `removeContainer` now accepts an optional `force` (Boolean) parameter that passes `?force=true` to the Docker API (equivalent to `docker rm -f`).

#### `DockerLogParser.js`

A parser for Docker's non-TTY multiplexed log streams.

Responsibilities:

- Decode 8-byte Docker stream headers (stream type, reserved bytes, payload length).
- Separate stdout, stderr, and plain-text output.
- Handle graceful degradation when headers are malformed.
- Guard against oversized frames (64 MiB limit).

Supported Stream Modes:

- **`detect`** — First 8 bytes determine multiplexed vs. plain mode.
- **`multiplexed`** — Parses 8-byte headers and extracts stdout/stderr frames.
- **`plain`** — TTY fallback; treats all data as plain stdout text.

Error resilience: invalid UTF-8 falls back to raw bytes; malformed headers mid-stream trigger graceful fallback to plain mode.

### Layer 3 — C++ Communication Layer

#### `UnixSocketBridge`

The `UnixSocketBridge` exposes a small, QML-friendly surface (three request-initiation methods and one stop method) backed by three distinct code paths:

1. **One-shot Unix-socket HTTP** (`sendHttpRequest`) — request/response over `QLocalSocket` with full HTTP parsing.
2. **Persistent Unix-socket streaming** (`startStreamingRequest`) — incremental chunked/length-delimited decoder over `QLocalSocket`.
3. **HTTP/HTTPS streaming** (`startHttpStreamingRequest`) — Docker raw log stream via `QNetworkAccessManager`.

All three paths funnel completion into the same `streamingData`/`streamingFinished` (or `requestFinished` for one-shot) signal contract, so the QML layer has a single way to observe results regardless of transport.

**Public API (Q_INVOKABLE) - QML-exposed:**

| Method                      | Signature                                                                         | Purpose                                                                                                      |
| --------------------------- | --------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `startHttpStreamingRequest` | `QString startHttpStreamingRequest(const QString &url, const QString &requestId)` | Starts a persistent Docker log stream over HTTP/HTTPS using `QNetworkAccessManager`. Returns the request ID. |
| `sendHttpRequest`           | `void sendHttpRequest(socketPath, method, endpoint, body, requestId)`             | Performs a one-shot Docker Engine API request over a Unix socket.                                            |
| `startStreamingRequest`     | `QString startStreamingRequest(socketPath, method, endpoint, body, requestId)`    | Starts a persistent, chunked or length-delimited Docker API stream over a Unix socket.                       |
| `stopStreamingRequest`      | `void stopStreamingRequest(requestId)`                                            | Cancels and cleans up any active stream (Unix-socket or HTTP) with the given ID.                             |

**Signals:**

| Signal              | Parameters                                              | Purpose                                                       |
| ------------------- | ------------------------------------------------------- | ------------------------------------------------------------- |
| `requestFinished`   | `(const QString &requestId, const QVariantMap &result)` | Emitted when a one-shot request completes.                    |
| `streamingData`     | `(const QString &requestId, const QString &data)`       | Emits decoded HTTP response-body bytes as they arrive.        |
| `streamingFinished` | `(const QString &requestId, const QVariantMap &result)` | Emitted when a streaming request finishes (success or error). |

**Member State:**

| Member                          | Type                                      | Purpose                                          |
| ------------------------------- | ----------------------------------------- | ------------------------------------------------ |
| `m_activeStreamingRequests`     | `QHash<QString, StreamingRequestState *>` | Tracks in-flight Unix-socket streaming requests. |
| `m_networkAccessManager`        | `QNetworkAccessManager *`                 | Used for HTTP/HTTPS log streaming.               |
| `m_activeHttpStreamingRequests` | `QHash<QString, QPointer<QNetworkReply>>` | Tracks in-flight HTTP streaming requests.        |

**Key Behaviors and Design Notes:**

- **Timeouts**: A 10-second connection timeout is applied to socket connect and HTTP streaming header arrival. Streaming requests have no total-duration timeout so long-running Docker log streams are not interrupted.
- **Size limits**: `MaxHeaderBytes` = 64 KiB, `MaxResponseBytes` = 64 MiB, `MaxErrorBodyBytes` = 1 MiB.
- **Chunked decoding**: Both one-shot and streaming paths implement RFC 7230 chunked transfer decoding. The streaming decoder is an incremental state machine driven by `QLocalSocket::readyRead`, emitting decoded chunks via `streamingData` as they arrive.
- **Lifecycle safety**: State objects are removed from the active-request maps _before_ emitting the completion signal, so QML handlers that call `stopStreamingRequest` synchronously are safe. All state objects use `deleteLater()` for deferred cleanup.
- **Reusing request IDs**: Calling `startStreamingRequest` or `startHttpStreamingRequest` with an existing ID cancels and replaces the previous stream for that ID.

Responsibilities:

- Manage Docker server connections.
- Handle HTTP requests for remote Docker API endpoints.
- Convert Docker responses into application data.

#### `SshTunnelManager` (SSH tunnel forwarding)

Location: `src/SshTunnelManager.h`, `src/SshTunnelManager.cpp`

A `QObject` subclass registered as a QML element via `QML_ELEMENT`. Manages OpenSSH-based TCP port forwarding tunnels to remote Docker Unix sockets.

**QML-exposed methods:**

| Method                                | Purpose                                                     |
| ------------------------------------- | ----------------------------------------------------------- |
| `startTunnel(serverId, sshHost, ...)` | Start an SSH tunnel and return a local `http://` URL.       |
| `stopTunnel(serverId)`                | Stop a specific tunnel.                                     |
| `stopAllTunnels()`                    | Stop every active tunnel.                                   |
| `tunnelUrl(serverId)`                 | Return the local HTTP URL when the tunnel is ready.         |
| `isTunnelActive(serverId)`            | Check whether the tunnel has completed its readiness probe. |

**Signals:**

| Signal          | Parameters             | Purpose                                 |
| --------------- | ---------------------- | --------------------------------------- |
| `tunnelStarted` | `(serverId, localUrl)` | Tunnel is ready for Docker API traffic. |
| `tunnelFailed`  | `(serverId, error)`    | Tunnel failed or was terminated.        |
| `tunnelStopped` | `(serverId)`           | Tunnel was explicitly stopped.          |
| `tunnelOutput`  | `(serverId, output)`   | Raw SSH stdout/stderr output.           |

**Key design behaviors:**

- **Startup sequence:** Allocates an ephemeral local port, starts `ssh -N -T`, probes the forwarded port with `QTcpSocket`, emits `tunnelStarted` when the probe succeeds.
- **Timeout:** 10-second startup timeout; on failure, the process is terminated and a `tunnelFailed` signal is emitted.
- **Health monitoring:** `ServerAliveInterval=30`, `ServerAliveCountMax=3`; `ExitOnForwardFailure=yes` ensures immediate `tunnelFailed` on port-forward failure.
- **Identity expansion:** `~/` is expanded via `QDir::home()` for the identity file.
- **Lifecycle:** Replaced tunnels are stopped before a new one starts; on destruction all tunnels are torn down.

#### `ContainerShellLauncher` (interactive container shell)

Location: `src/ContainerShellLauncher.h`, `src/ContainerShellLauncher.cpp`

A `QObject` subclass registered as a QML element under `OpenSquares.DockHub` that orchestrates interactive terminal sessions into containers.

**QML-exposed API:**

| Method | Signature                                                                                          | Purpose                                                                                                       |
| ------ | -------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `open` | `bool open(const QString &containerId, const QVariantMap &server, const QString &terminalProgram)` | Launches the configured terminal emulator with an appropriate `docker exec` command based on connection type. |

**Connection-type-specific behavior:**

| Connection Type | Mechanism                                                                                                                                                                                                       |
| --------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `socket`        | `QProcess::startDetached(terminal, [..., "docker", "exec", "-it", containerId, "bash" \| "/bin/bash" \| "sh"])`                                                                                                 |
| `http` (proxy)  | Sends a 403-probe (malformed POST to `/containers/{id}/exec`); if the proxy returns 400 (Docker rejected the JSON), launches the terminal. A 403 means authorization is blocked — the terminal is not launched. |
| `ssh` (tunnel)  | Builds `ssh -t` with identity file resolution, runs `docker exec` over the tunnel.                                                                                                                              |

**Shell selection command:**

The launcher uses a helper shell function (`docker_cli`) that checks the `DOCKHUB_DOCKER_HOST` environment variable for proxy connections, falling back to `docker` directly. It attempts `bash`, then `/bin/bash`, then `sh` in sequence.

**Error reporting:**

Emits `shellError(int httpStatus, QString message)` on failure (e.g., proxy 403, terminal cannot start, SSH host unreachable).

**File locations:**

| File                             | Role                                                                                                           |
| -------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `src/ContainerShellLauncher.h`   | Public header declaring the `ContainerShellLauncher` QObject, its QML-exposed API, and signals.                |
| `src/ContainerShellLauncher.cpp` | Implementation: terminal program parsing, SSH/HTTP/socket connection orchestration for `docker exec` sessions. |

### Layer 4 — Docker Engine API Layer

Remote connections:

- **DockerApi.js** — Uses Docker Engine HTTP API over TCP.
- Supports standard Docker API endpoints: `/ping`, `/info`, `/version`, `/containers/json`, `/images/json`, `/networks`, `/volumes`, `/events`, `/stats`, `/logs`, `/inspect`, lifecycle actions.

Local connections:

- **UnixSocketBridge.cpp** — Uses Unix domain sockets through `QLocalSocket`.
- Communicates via `/var/run/docker.sock` (rootful) or `/run/user/<UID>/docker.sock` (rootless).

### Data Flow

**Example: Fetching containers.**

1. QML component (e.g., `DashboardController`) requests container information.

2. **Example: Fetching containers**

    2.1 JavaScript `DockerApi.js` routes the request, selecting the correct connection type.

    2.2 C++ backend receives the request via `UnixSocketBridge` (local) or `DockerClient` (remote).

3. **Example: Fetching containers (SSH tunnel)**

    3.1 `isLocalServer()` checks `connectionType`; for `"ssh"` the server is treated as local.

    3.2 `SshTunnelManager.startTunnel()` is called; when `tunnelStarted` fires, `connectionReady` is set to `true` and `url` is updated to the local `http://127.0.0.1:<port>` endpoint.

4. Docker API request is executed over the correct transport.
5. Docker response is parsed.
6. C++ emits signals (`streamingData`, `requestFinished`, `streamingFinished`).
7. JavaScript wrapper processes results and passes to QML.
8. QML updates the interface.

**Example: Streaming container logs**

1. QML opens `ContainerLogsPage`.
2. `DockerApi.js::streamContainerLogs()` detects local vs. remote server.
3. For local servers, `UnixSocketBridge::startStreamingRequest()` opens a Unix socket connection.
4. `DockerLogParser.js` decodes 8-byte multiplex headers to separate stdout/stderr.
5. Decoded log data flows back to QML for display.

**Detail Navigation Flow:**

1. User clicks a resource list item (`ImageListItem`, `NetworkListItem`, etc.).
2. The item emits `clicked()` with `modelData`.
3. `DashboardController.openResourceDetail(modelData)` sets `selectedResourceItem` and `detailKind`.
4. `ResourceItemsPage` detects `detailKind !== ""` and hides the list, showing the appropriate detail Flickable.
5. Clicking a back arrow or closing the detail resets `detailKind` to `""`, restoring the list.

### Connection Responsibilities

| Connection Type       | Transport                                 |
| --------------------- | ----------------------------------------- |
| Remote Docker servers | HTTP API over TCP                         |
| Socket proxy          | HTTP API over TCP                         |
| Local Docker servers  | Unix domain socket via `QLocalSocket`     |
| SSH tunnels           | OpenSSH `ssh -N -T` local port forwarding |

### Configuration Layer (KCFG + QML Config Pages)

DockHub's configuration schema (`main.xml`) was expanded from 12 entries to 30+ entries:

| Entry                                          | Type                                                                  | Purpose |
| ---------------------------------------------- | --------------------------------------------------------------------- | ------- |
| `containerLayout` (Int)                        | Replaces the old `compactLayout` (Bool). `0` = Standard, `1` = Modern |         |
| `showDetailedMetadataRow` (Bool)               | Toggle metadata row in container list items                           |         |
| `terminalProgram` (String)                     | Terminal emulator command for shell access (default `konsole`)        |         |
| `tooltipRefreshInterval` (Int)                 | Tooltip auto-refresh period in seconds                                |         |
| `showCompactBadge` (Bool)                      | Enable/disable the server icon count badge                            |         |
| `compactBadgeFontSize` (Int)                   | Badge text font size                                                  |         |
| `compactBadgeStat1/2/3` (String + Bool)        | Configurable badge stat slots                                         |         |
| `statusRunningLight/Dark` (String)             | Container running status colors                                       |         |
| `statusStoppedLight/Dark` (String)             | Container stopped status colors                                       |         |
| `statusPausedLight/Dark` (String)              | Container paused status colors                                        |         |
| `statusRestartingLight/Dark` (String)          | Container restarting status colors                                    |         |
| `statusFailedLight/Dark` (String)              | Container failed status colors                                        |         |
| `usageUsedColor` / `usageUnusedColor` (String) | Usage tag colors                                                      |         |

The `ConfigColors.qml` page provides color pickers for these entries. The `ConfigGeneral.qml` page consolidates the non-color settings and references the color properties.

> **Migration risk:** The old `compactLayout` Bool entry is replaced by `containerLayout` Int. Existing configurations without `containerLayout` will default to `0` (Standard layout). Old configurations without color entries will fall back to hardcoded theme colors.

### Important Design Constraints

- Multiple servers must work independently.
- Connection handling must remain isolated.
- QML should not contain Docker API logic.
- Backend communication should remain reusable.
- Log streams must handle multiplexed stdout/stderr correctly.
- Chunked transfer decoding must follow RFC 7230 for streaming responses.
- All streaming state must be safe for synchronous cancellation.

### New Component Responsibility Map

| Component                       | Role                                                                          |
| ------------------------------- | ----------------------------------------------------------------------------- |
| `ContainerShellLauncher` (C++)  | Terminal exec session orchestrator for containers across all connection types |
| `ContainerListItemModern` (QML) | Single-row modern container overview layout                                   |
| `ImageDetail` (QML)             | Full-screen image detail with labels, environment, layers, history            |
| `NetworkDetail` (QML)           | Full-screen network detail with IPAM and attached containers                  |
| `StackDetail` (QML)             | Full-screen stack detail with container list                                  |
| `VolumeDetail` (QML)            | Full-screen volume detail with mountpoint and attached containers             |
| `DetailScrollBar` (QML)         | Auto-hiding vertical scrollbar (700ms fade-out)                               |
| `PaginationControl` (QML)       | Reusable pagination widget                                                    |
| `Tag` / `UsageTag` (QML)        | Rounded badge primitives                                                      |
| `Compact` / `Tooltip` (QML)     | Server icon badge and floating statistics tooltip                             |
| `ConfigColors` (QML)            | Dedicated color configuration page                                            |

## Adding a New Feature

### Step 1: Add API Functions

If the feature requires Docker API calls, add functions to `DockerApi.js` following the existing pattern:

```javascript
// Example: New feature endpoint
function myFeature(server, callback) {
  request(server, "GET", "/my/feature", null, callback);
}
```

For C++ features (e.g., new terminal command), add a `Q_INVOKABLE` method to `ContainerShellLauncher.h` and implement it in `.cpp`.

### Step 2: Create UI Components

Create QML components in `contents/ui/components/`:

```qml
pragma ComponentBehavior: Bound

import QtQuick
import org.kde.kirigami as Kirigami

// Example: New feature component
Item {
    id: myFeatureComponent

    property var controller

    ColumnLayout {
        anchors.fill: parent

        Kirigami.Card {
            Layout.fillWidth: true
            text: myFeatureComponent.controller.i18n("My Feature")
        }
    }
}
```

### Step 3: Update Dashboard Controller

Modify `DashboardController.qml` to handle new data:

```qml
// Example: Handle new resource
if (resource === "myFeature") {
    myFeatureComponent.visible = true
    myFeatureComponent.controller = page
}
```

For detail navigation, add an entry in the `switch` statement of `ResourceItemsPage`:

```qml
case "MyFeature":
    return myFeatureDetailComponent;
```

### Step 4: Add Translations

Add strings to `contents/ui/shared/Strings.qml`:

```qml
readonly property string myFeatureTitle: i18n("My Feature")
```

### Step 5: Wire Everything Up

Update `main.qml` to include the new component and connect signals/slots. Register new C++ types in the CMakeLists.txt if needed.

## Debugging Tips

### Enable Console Logging

The `DockerApi.js` module logs requests and responses:

```javascript
console.log(
  "[DockHub API] -> " +
    serverLabel +
    " " +
    resource +
    " " +
    method +
    " " +
    path,
);
console.log(
  "[DockHub API] <- " +
    serverLabel +
    " " +
    resource +
    " " +
    result.status +
    " " +
    (Date.now() - startedAt) +
    " ms",
);
```

### Check Docker API

Verify Docker is accessible:

```bash
curl http://localhost:2375/version
```

### View QML Errors

- Check system logs: `journalctl --user -f -o cat _COMM=plasmashell | grep 'DockHub'`
- Use `qmlscene` from Qt 6 to inspect UI locally
- Enable QML debugging: `export QML_DEBUG=enabled`

### Test with Mock Data

Create test servers with mock data to verify features without needing Docker running. Use `ContainerData.js` helpers to format mock containers for testing.

### Debugging Shell Launcher

To debug the shell launcher:

```bash
# Test terminal command manually:
konsole -e docker exec -it <container_id> bash

# Test SSH tunnel:
ssh -N -T -L 2376:/var/run/docker.sock user@remote

# Test 403-probe for HTTP proxy:
curl -X POST -d '{http://proxy:4375/containers/id/exec'
# Should return 403 if proxy blocks POST access
```

## Code Style

### QML Style

- Use `pragma ComponentBehavior: Bound` for reusable components
- Use explicit imports (`import "path" as Alias`)
- Use descriptive component IDs
- Use `Layout.fillWidth/Height` for containers
- Prefer `Flickable` over `ScrollView` for full-page detail views
- Use `Tag` and `UsageTag` for status badges instead of inline text
- Use `DetailScrollBar` for auto-hiding scrollbars in detail pages

### JavaScript Style

- Use `// ------------------------------------------------------------------` for section comments
- Use descriptive function names
- Handle errors gracefully (e.g., JSON parsing)
- Use `DockerApi.js` pattern for API wrappers

### Translation Style

- Use `i18n("string")` for all user-facing text
- Use `QString.arg()` for formatting values
- Keep strings concise but descriptive

## Testing

### Manual Testing Checklist

- [ ] Add a new server and verify it appears in the list
- [ ] View containers and verify stats update
- [ ] Search containers by name/image/port/IP
- [ ] View a container detail page (full-screen navigation)
- [ ] Copy container ID/name/port mappings
- [ ] View images, networks, volumes, events with detail pages
- [ ] Configure refresh intervals
- [ ] Test all context menu actions (start, stop, pause, shell access)
- [ ] Test shell access with socket, HTTP proxy, and SSH connections
- [ ] Test with an unreachable server
- [ ] Test with Docker not running
- [ ] Verify compact badge renders correctly
- [ ] Verify tooltip refreshes at configured interval

### Edge Cases

- Empty container list
- Server with no containers
- Very large number of containers
- Slow/unresponsive Docker API
- Docker API returning malformed JSON
- Network timeouts
- SSH tunnel drops mid-session
- Terminal program not found

## Known Issues

_List known issues here as they are discovered_

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Add translations if needed
6. Submit a pull request

## License

DockHub is licensed under the GNU General Public License v3 or later. See the [LICENSE](LICENSE) file for details.
