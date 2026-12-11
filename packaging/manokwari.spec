Name:           manokwari
Version:        1.0.0
Release:        0
Summary:        Manokwari desktop panel (Reborn fork, work in progress)
License:        GPL-2.0-only AND CC-BY-SA-3.0 AND CC-BY-SA-4.0
URL:            https://github.com/cho2/manokwari
Source0:        %{name}-%{version}.tar.xz

BuildRequires:  vala
BuildRequires:  meson
BuildRequires:  ninja
BuildRequires:  gcc
BuildRequires:  intltool
BuildRequires:  gettext-tools
BuildRequires:  pkgconfig(glib-2.0)
BuildRequires:  pkgconfig(gio-unix-2.0)
BuildRequires:  pkgconfig(gtk+-3.0)
BuildRequires:  pkgconfig(gdk-3.0)
BuildRequires:  pkgconfig(atk)
BuildRequires:  pkgconfig(gee-0.8)
BuildRequires:  pkgconfig(cairo)
BuildRequires:  pkgconfig(libwnck-3.0)
BuildRequires:  pkgconfig(libnotify)
BuildRequires:  pkgconfig(x11)

Requires:       openbox
Requires:       picom
Requires:       light-locker
Requires:       nitrogen
Requires:       obconf
Requires:       lxappearance-obconf

%description
Manokwari reborn

%prep
%setup -q

%build
%meson
%meson_build

%install
%meson_install

%files
%license COPYING
%doc README.md
%{_bindir}/manokwari
%{_bindir}/manokwari-session
%{_datadir}/xsessions/manokwari.desktop
%{_datadir}/fonts/manokwari/
%{_datadir}/%{name}/
%{_datadir}/locale/id/LC_MESSAGES/%{name}.mo
%dir %{_datadir}/locale/gay
%dir %{_datadir}/locale/gay/LC_MESSAGES
%{_datadir}/locale/gay/LC_MESSAGES/%{name}.mo
%dir %{_datadir}/locale/jv
%dir %{_datadir}/locale/jv/LC_MESSAGES
%{_datadir}/locale/jv/LC_MESSAGES/%{name}.mo
%dir %{_datadir}/locale/su
%dir %{_datadir}/locale/su/LC_MESSAGES
%{_datadir}/locale/su/LC_MESSAGES/%{name}.mo

%post
/usr/bin/fc-cache %{_datadir}/fonts/manokwari &>/dev/null || :

%postun
/usr/bin/fc-cache %{_datadir}/fonts/manokwari &>/dev/null || :

%changelog
