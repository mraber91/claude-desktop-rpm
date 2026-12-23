# claude-desktop-rpm

Workflows, um das offizielle DEB-Paket der **Claude-Desktop-App** (mit Claude Code
und Cowork) in ein RPM umzubauen. Zielsystem: x86_64. Es geht nicht um die CLI.

| Datei | Inhalt |
|---|---|
| [docs/einschraenkungen.md](docs/einschraenkungen.md) | Was beim Umbau verloren geht oder anders ist |
| [workflows/deb-zu-rpm.md](workflows/deb-zu-rpm.md) | Ablauf: bauen, testen, aktualisieren |
| [scripts/update.sh](scripts/update.sh) | Neue Version bauen und installieren |
| [scripts/build-rpm.sh](scripts/build-rpm.sh) | Lädt, prüft und baut |
| [scripts/test-rpm.sh](scripts/test-rpm.sh) | Installationstest in einem Fedora-Container |
| [claude-desktop.spec](claude-desktop.spec) | RPM-Bauanleitung |

## Worum es geht

Anthropic veröffentlicht die Desktop-App für Linux als DEB in einem APT-Repository
(Beta, für Ubuntu und Debian). Ein offizielles RPM-Repository wurde am 2026-12-23
unter den naheliegenden Adressen nicht gefunden.

Umbauen heißt hier **umpacken**: Die Programmdateien bleiben Byte für Byte gleich.
Neu geschrieben werden nur die Metadaten (Abhängigkeiten, Dateiliste) und das, was
im DEB die Installationsskripte erledigen.

Anthropic PBC ist Rechteinhaber, die Lizenz ist proprietär. Das gebaute RPM ist
für den eigenen Gebrauch gedacht, nicht zur Weitergabe.

Es gibt auch Community-Projekte, z. B.
[aaddrick/claude-desktop-debian](https://github.com/aaddrick/claude-desktop-debian) und
[muneeb-i-khan/claude-desktop-fedora](https://github.com/muneeb-i-khan/claude-desktop-fedora)
(nicht von uns geprüft).
