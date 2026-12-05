Name:           ajazzy
Version:        %{_version}
Release:        1%{?dist}
Summary:        Configure AJAZZ gaming mice on Linux
License:        GPL-3.0-only
Source0:        %{name}-%{version}.tar.gz
BuildRequires:  gcc, make, which, pkgconf-pkg-config, gettext
BuildRequires:  gtk4-devel, libadwaita-devel, systemd-rpm-macros
Requires:       gtk4, libadwaita

%description
A reverse-engineered CLI (ajazzyctl) and GTK4 GUI (ajazzy-gui) for
setting DPI, report rate, RGB lighting, button remapping and macros
on AJAZZ mice, without the official Windows-only driver.

%prep
%setup -q

%build
make

%install
rm -rf %{buildroot}
install -Dm755 ajazzyctl %{buildroot}%{_bindir}/ajazzyctl
install -Dm755 ajazzy-gui %{buildroot}%{_bindir}/ajazzy-gui
install -Dm644 gui/io.github.geovane2dd.Ajazzy.desktop %{buildroot}%{_datadir}/applications/io.github.geovane2dd.Ajazzy.desktop
install -Dm644 gui/icons/io.github.geovane2dd.Ajazzy.svg %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/io.github.geovane2dd.Ajazzy.svg
install -d %{buildroot}%{_datadir}/ajazzy/images
install -m644 gui/images/*.png %{buildroot}%{_datadir}/ajazzy/images/
install -Dm644 locale/pt_BR/LC_MESSAGES/ajazzy.mo %{buildroot}%{_datadir}/locale/pt_BR/LC_MESSAGES/ajazzy.mo
install -Dm644 udev/71-ajazzy.rules %{buildroot}%{_prefix}/lib/udev/rules.d/71-ajazzy.rules

%files
%{_bindir}/ajazzyctl
%{_bindir}/ajazzy-gui
%{_datadir}/applications/io.github.geovane2dd.Ajazzy.desktop
%{_datadir}/icons/hicolor/scalable/apps/io.github.geovane2dd.Ajazzy.svg
%{_datadir}/ajazzy/images/
%{_datadir}/locale/pt_BR/LC_MESSAGES/ajazzy.mo
%{_prefix}/lib/udev/rules.d/71-ajazzy.rules

%post
udevadm control --reload-rules || :
udevadm trigger --subsystem-match=hidraw --action=change || :

%changelog
