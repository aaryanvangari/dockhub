# Troubleshooting

## Server appears offline or unreachable

- Verify that the Docker daemon is running.
- Check that the configured endpoint or socket path is correct.
- Verify network connectivity to remote servers.
- Check firewall rules and proxy configuration.
- For HTTPS connections, verify the TLS configuration.

## Cannot connect to local Docker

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

## Cannot connect through a socket proxy

- Verify that the socket proxy is running.
- Check that the configured endpoint and port are correct.
- Ensure the proxy permits the Docker API operations DockHub requires.
- Check the proxy logs for errors.

## Cannot read container statistics

- Verify that the Docker daemon is responding correctly.
- Check whether the configured connection method permits access to the required API endpoints.
- Inspect Docker daemon and socket proxy logs for errors.

## Empty server list

- Open **Configure DockHub → Servers**.
- Add a server with a valid connection configuration.
- Ensure the server is enabled.
- Refresh the dashboard.

## SSH tunnel does not connect

- Verify the SSH host is reachable and the port is correct.
- Check that the SSH user has permission to access the remote Docker socket.
- Verify the SSH identity file exists and has correct permissions.
- Check that OpenSSH is installed (`ssh -V`).
- Inspect terminal output for SSH errors.

## Check the logs

```bash
journalctl --user -f -o cat _COMM=plasmashell | grep --line-buffered 'DockHub'
```
