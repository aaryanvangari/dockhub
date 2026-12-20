# Docker Connection Methods

DockHub supports multiple ways to connect to Docker servers.

## 1. Remote Docker API

Connect directly to a Docker Engine API endpoint over HTTP or HTTPS.

Example:

```text
http://192.168.1.100:2375
```

The Docker API must be accessible from the machine running DockHub.

## 2. Docker Socket Proxy

Connect through a Docker socket proxy instead of exposing the complete Docker Engine API.

Example:

```text
http://192.168.1.100:4375
```

A socket proxy can restrict which Docker API operations are accessible to remote clients.

## 3. Local Docker Unix Socket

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

## 4. SSH Tunnel to Remote Docker Socket

Connect to a Docker daemon running on a remote machine through an SSH tunnel. DockHub establishes a local TCP port forwarding tunnel via OpenSSH and exposes the remote Docker Unix socket as a local HTTP endpoint.

To configure this connection type:

- **SSH Host:** Remote machine hostname or IP address.
- **SSH Port:** SSH port (default 22).
- **SSH Username:** Username for authentication.
- **SSH Identity File:** Path to the SSH private key (e.g. `~/.ssh/id_ed25519`).
- **Remote Docker Socket:** Path to the Docker socket on the remote machine (e.g. `/var/run/docker.sock`).

The SSH tunnel is managed by the native C++ component (`SshTunnelManager`), which runs OpenSSH with `BatchMode=yes`, `ExitOnForwardFailure=yes`, and health checks via `ServerAliveInterval`.

## 5. Container Shell Access

DockHub can open an interactive terminal session into a running container from the container list item. It supports all three connection types:

- **Socket connections:** Launches the configured terminal emulator with `docker exec` to enter the container.
- **HTTP proxy connections:** Performs a 403-probe to verify proxy authorization before launching the terminal.
- **SSH tunnel connections:** Establishes the SSH tunnel and launches the terminal emulator with `ssh -t` forwarding the `docker exec` command.

The shell selection command attempts to enter a Bash shell first, falling back to `/bin/bash`, then to `sh`. Users configure the terminal program (defaulting to `konsole`) through the General settings.
