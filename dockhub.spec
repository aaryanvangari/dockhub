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

echo "===== OBS SOURCE DIRECTORY ====="
ls -la %{_sourcedir}

echo "===== PREPARED SOURCE DIRECTORY ====="
ls -la %{name}-%{version}

cd %{name}-%{version}

for archive in src.obscpio contents.obscpio; do
    if [ -f "$archive" ]; then
        cpio -idm --no-absolute-filenames < "$archive"
    fi
done

echo "===== LICENSE CHECK ====="
find . -maxdepth 3 -iname '*license*' -print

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
* Fri Dec 18 2026 Aaryan Vangari <aaryanvangari@gmail.com> - 4.0.0-1
- Initial Fedora RPM packaging