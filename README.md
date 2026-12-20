<div align="center">

<img src="contents/icons/logo.webp" width="80" alt="DockHub Logo" />

# DockHub

A hub for all your docker servers

[DockHub](https://dockhub.opensquares.in) is a KDE Plasma applet for managing multiple Docker server instances from a single desktop dashboard. It lets you connect to local and remote Docker daemons, monitor containers, images, networks and volumes, and view Docker events directly from your desktop.

[![KDE Store](https://img.shields.io/badge/KDE_Store-DockHub_for_KDE_Plasma-1d99f3?logo=kde&logoColor=white)](https://store.kde.org/p/2381533/)
[![KDE Plasma 6](https://img.shields.io/badge/KDE_Plasma-6-1d99f3?logo=kde&logoColor=white)](https://kde.org/plasma-desktop/)
[![Qt 6](https://img.shields.io/badge/Qt-6-41cd52?logo=qt&logoColor=white)](https://www.qt.io/)

[![CI](https://github.com/aaryanvangari/dockhub/actions/workflows/release.yml/badge.svg)](https://github.com/aaryanvangari/dockhub/actions/workflows/release.yml)
[![Release](https://img.shields.io/github/v/release/aaryanvangari/dockhub)](https://github.com/aaryanvangari/dockhub/releases)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue)](LICENSE)

<img src="contents/screenshots/Server_Dashboard_Compact.webp" width="566" alt="The widget's server view with paginated containers and tab entries for volumes, images, stacks, events. A search bar for searching containers based on description, IP, Ports, Image name etc." />

</div>

## Screenshots

<p align="center">
  <img src="contents/screenshots/Container_Detail.webp" alt="DockHub - Container Details" width="250">
  <img src="contents/screenshots/Events.webp" alt="DockHub - Events" width="250">
  <img src="contents/screenshots/Servers_Icon_Layout_Expanded.webp" alt="DockHub - Server Icons Layout Expanded" width="250">
  <img src="contents/screenshots/Server_Dashboard_Compact.webp" alt="DockHub - Servers - Compact" width="250">
  <img src="contents/screenshots/Settings_General_1.webp" alt="DockHub - Settings - 1" width="250">
  <img src="contents/screenshots/Settings_General_2.webp" alt="DockHub - Settings - 2" width="250">
  <img src="contents/screenshots/Settings_Servers.webp" alt="DockHub - Settings Servers" width="250">
  <img src="contents/screenshots/Settings_Colors.webp" alt="DockHub - Settings Colors" width="250">
  <img src="contents/screenshots/Tooltip.webp" alt="DockHub - Tooltip" width="250">
  <img src="contents/screenshots/Badges.webp" alt="DockHub - Badges" width="250">
</p>

## Videos

### Logs Streaming

[Logs_Streaming.mp4](https://github.com/user-attachments/assets/fccd59c2-dfb3-4472-a28a-a299537ed949)

## Documentation

- [Features](docs/features.md): Everything DockHub can do and more
- [Connection Methods](docs/connections.md): How DockHub connects to different servers
- [Install](docs/install.md): Installation process for DockHub via package managers, manual install and from source
- [Configuration](docs/configuration.md): All options to configure and customize your experience in DockHub
- [Troubleshooting](docs/troubleshooting.md): If you get any error probably we can help you out
- [Usage](docs/usage.md): If you are new to DockHub this guides you to use it
- [Release notes](./CHANGELOG.md): what changed in each version
- [Development](./DEVELOPMENT.md): Everything needed to build, along with project structure and insight into dev process
- [Architecture](./ARCHITECTURE.md): Trying to understand the inner works of DockHub then this is the place which explains architecture and more
- [KDE Store Description](./STORE.md): KDE Store description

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
- [Docker Engine API Documentation](https://docs.docker.com/reference/api/engine/)
- [Docker Engine Security](https://docs.docker.com/engine/security/)
- [OpenSSH](https://www.openssh.com/)
