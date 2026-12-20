# Usage

## Adding a Server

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

## Connecting to Docker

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

## Using the Dashboard

- **Server List:** View configured Docker servers, connection status and quick statistics.
- **Container List:** Browse containers and their resource statistics.
- **Resource Pages:** Explore the available Docker resources, including stacks, images, networks, volumes and events.
- **Resource Detail Pages:** Click any resource list item to open a full-screen detail view.
- **Container Actions:** Perform supported container operations directly from the applet.
- **Container Shell Access:** Open an interactive terminal session into a running container from its list item.
