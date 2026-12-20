# Configuration Options

## General Settings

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

## Colors Settings

- **Status Colors:** Customize the Light and Dark theme colors for container statuses (Running, Stopped, Paused, Restarting, Failed).
- **Usage Tag Colors:** Customize the colors for volume/disk "Used" and "Unused" indicators.

## Server Settings

- **Name:** Custom display name for the server.
- **Connection Type:** Select the connection method.
- **Host URL / Socket Path:** Configure the endpoint or Unix socket path.
- **Enabled:** Enable or disable the server.
- **SSH Configuration** (SSH connections only): SSH host, port, username, identity file, and remote Docker socket path.