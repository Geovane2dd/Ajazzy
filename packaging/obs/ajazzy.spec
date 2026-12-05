# openSUSE (and other RPM) recipe for the openSUSE Build Service.
# packaging/build-obs.sh fills in the version.
Name:           ajazzy
Version:        @VERSION@
Release:        0
Summary:        Configure AJAZZ gaming mice on Linux
License:        GPL-3.0-only
URL:            https://github.com/Geovane2dd/Ajazzy
Source0:        %{name}_%{version}.tar.xz
BuildRequires:  gcc
BuildRequires:  make
BuildRequires:  which
# a package name: the OBS scheduler cannot resolve /usr/bin/xgettext
BuildRequires:  gettext-tools
BuildRequires:  hicolor-icon-theme
BuildRequires:  pkgconfig(gtk4) >= 4.12
BuildRequires:  pkgconfig(libadwaita-1) >= 1.5

%description
A reverse-engineered CLI (ajazzyctl) and GTK4 GUI (ajazzy-gui) for
setting DPI, report rate, RGB lighting, button remapping and macros
on AJAZZ mice. Unofficial, not affiliated with AJAZZ.

%prep
%setup -q

%build
make CFLAGS="%{optflags} -std=c11"

%install
install -Dm755 ajazzyctl %{buildroot}%{_bindir}/ajazzyctl
install -Dm755 ajazzy-gui %{buildroot}%{_bindir}/ajazzy-gui
install -Dm644 gui/io.github.geovane2dd.Ajazzy.desktop %{buildroot}%{_datadir}/applications/io.github.geovane2dd.Ajazzy.desktop
install -Dm644 gui/icons/io.github.geovane2dd.Ajazzy.svg %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/io.github.geovane2dd.Ajazzy.svg
install -d %{buildroot}%{_datadir}/ajazzy/images
install -m644 gui/images/*.png %{buildroot}%{_datadir}/ajazzy/images/
install -Dm644 locale/pt_BR/LC_MESSAGES/ajazzy.mo %{buildroot}%{_datadir}/locale/pt_BR/LC_MESSAGES/ajazzy.mo
install -Dm644 udev/71-ajazzy.rules %{buildroot}%{_prefix}/lib/udev/rules.d/71-ajazzy.rules

%post
udevadm control --reload-rules || :
udevadm trigger --subsystem-match=hidraw --action=change || :

%files
%license LICENSE
%{_bindir}/ajazzyctl
%{_bindir}/ajazzy-gui
%{_datadir}/applications/io.github.geovane2dd.Ajazzy.desktop
%{_datadir}/icons/hicolor/scalable/apps/io.github.geovane2dd.Ajazzy.svg
%{_datadir}/ajazzy/
%{_datadir}/locale/pt_BR/LC_MESSAGES/ajazzy.mo
%dir %{_prefix}/lib/udev
%dir %{_prefix}/lib/udev/rules.d
%{_prefix}/lib/udev/rules.d/71-ajazzy.rules

%changelog
