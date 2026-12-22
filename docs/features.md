# Features

## Multi-Server Support

- Connect to multiple Docker servers across different hosts.
- Support for local rootful and rootless Docker installations.
- Support for remote Docker API endpoints.
- Support for Docker socket proxies.
- Support for SSH tunnels to remote Docker Unix sockets.
- Give each server a custom name for easy identification.
- Enable or disable individual servers independently.
- Monitor server connection health (online, offline or unreachable).

## Resource Monitoring

- **Containers:** View running and stopped containers with resource statistics, including CPU, memory, block I/O and network I/O.
- **Images:** Inspect Docker images, including labels, environment information and image history.
- **Networks:** View network configurations, IPAM settings and attached containers.
- **Volumes:** Inspect Docker volumes and their associated containers.
- **Events:** Monitor Docker daemon events, including container lifecycle changes and image operations.
- **Stacks:** View Docker compose stacks with container counts and nested container lists.
- **Container Logs:** Stream and view real-time container logs with auto-follow scrolling.

## Container Actions

- Start, stop, restart, pause and unpause containers.
- Force-remove containers (equivalent to `docker rm -f`).
- Stream and view real-time container logs.
- Open an interactive terminal session into a running container via the configured terminal emulator.
- Copy container IDs, names, port mappings and volume mappings to the clipboard.
- Search containers by name, image, port or IP address.

## Dashboard Overview

- View running and stopped container counts for each server.
- Inspect server information, including Docker version, architecture, kernel and operating system.
- View disk usage statistics.
- Monitor server health at a glance.

## Layouts

- Servers list with layouts like `2 Columns`, `3 Columns` and `Icons`.
- Containers can use a modern single-row overview layout or the standard expanded layout.
- Resource detail pages replace inline expand/collapse with dedicated full-screen Flickable views.

## Customization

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
