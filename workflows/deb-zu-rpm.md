# Workflow: DEB zu RPM

## 1. Voraussetzungen (Fedora)

    sudo dnf install rpm-build dpkg gnupg2 curl

## 2. Bauen

    ./scripts/build-rpm.sh             # neueste Version
    ./scripts/build-rpm.sh 19.56994.1  # bestimmte Version

Das Skript prüft Signatur und Prüfsummen, lädt das DEB nach `build/` und legt
das RPM in `dist/x86_64/` ab.

## 3. Testen

    ./scripts/test-rpm.sh

Braucht Docker oder Podman. Erwartet: keine fehlenden Bibliotheken, Sandbox
`4755 root`, Startversuch endet mit Exit 124.

## 4. Installieren

    sudo dnf install ./dist/x86_64/claude-desktop-*.rpm

## 5. Aktualisieren

    ./scripts/update.sh           # prüfen, bauen, installieren
    ./scripts/update.sh --check   # nur prüfen (Exit 10 = Update verfügbar)

Als normaler Benutzer starten; nach dem `sudo`-Passwort wird erst bei der
Installation gefragt. Danach die App ganz beenden und neu starten.
Ist noch nichts installiert, installiert das Skript die neueste Version.

## Wenn der Build wegen geänderter Maintainer-Skripte abbricht

1. Altes und neues Skript vergleichen:
   `dpkg-deb -e build/<paket>.deb /tmp/ctl`
2. Neue Aktionen in `claude-desktop.spec` nachbilden.
3. Prüfsummen erneuern:
   `(cd /tmp/ctl && sha256sum postinst postrm) > keys/maintainer-scripts.sha256`

## Wenn `rpmbuild` »unpackaged files« meldet

Das DEB enthält neue Dateien. In `%files` ergänzen.
