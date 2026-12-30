Name:           dockhub
Version:        4.5.0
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
BuildRequires:  kf6-kcoreaddons-devel
BuildRequires:  kf6-kconfig-devel
BuildRequires:  cpio

Requires:       plasma-workspace

%description
DockHub is a KDE Plasma applet for managing multiple Docker server
instances from a single desktop dashboard.

It lets you connect to local and remote Docker daemons, monitor
containers, images, networks and volumes, and view Docker events
directly from your desktop.

%prep
mkdir -p %{name}-%{version}
cp -av %{_sourcedir}/. %{name}-%{version}/

cd %{name}-%{version}

for archive in src.obscpio contents.obscpio; do
    if [ -f "$archive" ]; then
        cpio -idm --no-absolute-filenames < "$archive"
    fi
done

%build
cd %{name}-%{version}
%cmake
%cmake_build

%install
cd %{name}-%{version}
%cmake_install

install -D -m 644 LICENSE \
    %{buildroot}%{_licensedir}/%{name}/LICENSE

%files
%license %{_licensedir}/%{name}/LICENSE
%{_datadir}/plasma/plasmoids/com.opensquares.dockhub/
%{_libdir}/qt6/qml/OpenSquares/DockHub/

%changelog
* Wed Dec 30 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.5.0-1
- Handle ANSI escape sequences in logs
- Export compile commands
- Add AI agent development guidelines
- Standardize project development conventions
- Fix linting issue in ARCHITECTURE.md
- Formatted c++ code
- Formatting code as per qmlformat

* Tue Dec 29 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.4.0-1
- Moved logs colors to settings page
- colorize log output
- Fixed space issues in Port mappings by placing in a row
- Added homepage in debian/control file
- Organzied documents into separate files and updated README.md
- Updated screenshots to webp versions and added logo

* Sat Dec 19 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.3.0-1
- Added OpenDesktop publish action file descriptions

* Sat Dec 19 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.2.0-1
- OpenDesktop publish integration
- Updated README.md with latest installation instructions via OBS

* Sat Dec 19 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.1.0-1
- Corrected days in debian changelog
- Added CHANGELOG.md till the latest tag v4.0.0-1
- Added description for KDE Store
- Removed debug statements from spec file
- Setting explicit location of LICENSE
- Checking working dir for LICENSE
- LICENSE check
- Added kf6-kconfig-devel for building rpm using OBS
- Added KF6CoreAddons for rpm build using OBS
- cpio extraction for OBS rpm builds
- Added dockhub.spec for rpm builds through OBS
- Updated documentation

* Fri Dec 18 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.0.0-1
- Initial Fedora RPM packaging