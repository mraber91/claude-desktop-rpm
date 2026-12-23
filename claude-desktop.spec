# Binaries unverändert übernehmen: kein Strip, keine Debuginfo, keine Build-IDs
%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none
# Mitgelieferte Bibliotheken nicht systemweit als "Provides" anbieten
%global __provides_exclude_from ^/usr/lib/claude-desktop/.*$
%global __requires_exclude ^libffmpeg\\.so.*$

%global appdir /usr/lib/claude-desktop

Name:       claude-desktop
Version:    %{cd_version}
# 0.x sortiert vor einem möglichen offiziellen RPM mit Release 1
Release:    0.1.deb2rpm
ExclusiveArch: x86_64
Summary:    Desktop application for Claude.ai
License:    LicenseRef-Anthropic-Proprietary
URL:        https://claude.ai

# Bibliotheken, gegen die gelinkt wird, ermittelt rpmbuild selbst.
# Hier steht nur, was zur Laufzeit nachgeladen oder aufgerufen wird.
Requires:   at-spi2-core
Requires:   glib2
Requires:   libnotify
Requires:   libsecret
Requires:   libuuid
Requires:   libXtst
Requires:   pipewire-libs
Requires:   xdg-utils
Requires:   xdg-desktop-portal
Requires:   (xdg-desktop-portal-gtk or xdg-desktop-portal-gnome or xdg-desktop-portal-kde)

Recommends: ca-certificates
Recommends: gnome-keyring
Recommends: libayatana-appindicator-gtk3
# Claude Code und Cowork
Recommends: bubblewrap
Recommends: socat
Recommends: openssh-clients
Recommends: virtiofsd
Recommends: qemu-system-x86-core
Recommends: edk2-ovmf
Suggests:   gjs

%description
Lokal aus dem offiziellen DEB-Paket umgebaut. Nicht zur Weitergabe.
Updates kommen nicht automatisch: neu bauen und installieren.

%install
cp -a %{cd_payload}/. %{buildroot}/
rm -rf %{buildroot}/usr/share/lintian
# Was das DEB im postinst anlegt, gehört hier direkt ins Paket
sp=%{buildroot}%{appdir}/resources/gnome-search-provider
install -Dm644 $sp/com.anthropic.Claude.search-provider.ini \
    %{buildroot}/usr/share/gnome-shell/search-providers/com.anthropic.Claude.search-provider.ini
install -Dm644 $sp/com.anthropic.Claude.SearchProvider.service \
    %{buildroot}/usr/share/dbus-1/services/com.anthropic.Claude.SearchProvider.service
install -Dm644 %{buildroot}%{appdir}/resources/linux-mime/com.anthropic.Claude.xml \
    %{buildroot}/usr/share/mime/packages/com.anthropic.Claude.xml

%files
# Dateirechte kommen aus dem DEB, inklusive setuid auf chrome-sandbox
%defattr(-,root,root,-)
/usr/bin/claude-desktop
%{appdir}
/usr/share/applications/com.anthropic.Claude.desktop
/usr/share/icons/hicolor/*/apps/claude-desktop.png
/usr/share/pixmaps/claude-desktop.png
/usr/share/gnome-shell/search-providers/com.anthropic.Claude.search-provider.ini
/usr/share/dbus-1/services/com.anthropic.Claude.SearchProvider.service
/usr/share/mime/packages/com.anthropic.Claude.xml
%license /usr/share/doc/claude-desktop/copyright
