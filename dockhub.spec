Name:           dockhub
Version:        4.0.0
Release:        1%{?dist}
Summary:        KDE Plasma applet for managing multiple Docker servers

License:        GPL-3.0-or-later
URL:            https://github.com/aaryanvangari/dockhub

BuildRequires:  gcc-c++
BuildRequires:  cmake
BuildRequires:  ninja-build
BuildRequires:  extra-cmake-modules
BuildRequires:  qt6-qtbase-devel
BuildRequires:  qt6-qtdeclarative-devel
BuildRequires:  libplasma-devel

Requires:       plasma-workspace

%description
DockHub is a KDE Plasma applet for managing multiple Docker server
instances from a single desktop dashboard.

It lets you connect to local and remote Docker daemons, monitor
containers, images, networks and volumes, and view Docker events
directly from your desktop.

%prep
# OBS SCM Bridge provides the Git repository contents directly.
# No source archive extraction is necessary.

%build
%cmake
%cmake_build

%install
%cmake_install

%files
%license LICENSE
%{_datadir}/plasma/plasmoids/com.opensquares.dockhub/
%{_libdir}/qt6/qml/OpenSquares/DockHub/

%changelog
* Fri Dec 18 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.0.0-1
- Initial Fedora RPM packaging