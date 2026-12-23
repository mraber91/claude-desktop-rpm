# Einschränkungen beim Umbau von DEB zu RPM

Stand: 2026-12-23, claude-desktop 19.56994.1, amd64.

## Grundsätzlich (gilt für jeden DEB→RPM-Umbau)

| Thema | Problem | Unsere Lösung |
|---|---|---|
| Abhängigkeiten | Paketnamen unterscheiden sich, Versionen und Alternativen lassen sich nicht 1:1 übernehmen | Bibliotheken ermittelt `rpmbuild` selbst, der Rest steht von Hand in der Spec |
| Maintainer-Skripte | `postinst`/`postrm` setzen Debian voraus und laufen mit anderen Parametern | Nicht übernehmen, sondern nachbilden |
| Strippen, Build-IDs | `rpmbuild` verändert Binaries standardmäßig | Abgeschaltet |
| Mitgelieferte Bibliotheken | Würden systemweit als `Provides` angeboten | Ausgefiltert |
| Signatur | Die Signatur des APT-Repos gilt nicht für das RPM | Beim Bauen geprüft; das RPM selbst ist unsigniert |
| `alien` | Übersetzt Abhängigkeiten nicht zuverlässig und übernimmt Skripte ungeprüft | Eigene Spec |

## Speziell bei Claude Desktop

### Fällt weg

- **Automatische Updates.** Das `postinst` richtet das APT-Repo ein. Das RPM hat
  keine Update-Quelle: Für jede neue Version `./scripts/update.sh` ausführen.
- **AppArmor-Profil.** Ist für Ubuntu gedacht. Fedora nutzt SELinux.

### Wird nachgebildet

- GNOME-Suchanbieter (braucht `gjs`) und MIME-Typen (`.mcpb`, `.dxt`, `.skill`):
  liegen direkt im Paket.
- `chrome-sandbox` bleibt setuid root (4755), wie im DEB.
- `/usr/bin/ccd`: Das `postinst` legt den Link nur an, wenn die App ein `ccd`
  mitbringt. Diese Version tut das nicht. **Bei neuen Versionen prüfen.**

### Kann anders funktionieren

- **Cowork** startet eine VM und sucht feste Pfade:
  `/usr/bin/qemu-system-x86_64`, `/usr/share/OVMF/OVMF_CODE_4M.fd` oder
  `OVMF_CODE.fd`, `/usr/libexec/virtiofsd` oder `/usr/bin/virtiofsd`, dazu KVM.
  Ob Fedoras `edk2-ovmf` diese Pfade liefert, ist **noch nicht geprüft**.
  RHEL und Klone liefern QEMU als `/usr/libexec/qemu-kvm`; dort ist zu erwarten,
  dass Cowork nicht startet.
- **Hinweistexte der App** nennen `sudo apt install …`. Unter Fedora entsprechend
  `sudo dnf install qemu-system-x86-core edk2-ovmf virtiofsd` verwenden.
- **glibc ≥ 2.34** nötig: RHEL 9 oder neuer, aktuelle Fedora.
- **Installationspfad** bleibt `/usr/lib/claude-desktop` (nicht `lib64`), weil er
  fest verdrahtet ist.
- **Kein Hersteller-Support:** Offiziell unterstützt sind Ubuntu und Debian.

## Teststand

| Prüfung | Ergebnis |
|---|---|
| RPM bauen (auf Debian trixie, rpm 4.20) | erfolgreich |
| Dateiinhalte RPM gegen DEB | identisch bis auf die nachgebildeten Dateien und `lintian` |
| Installation unter Fedora | **offen** (Fedora-Mirrors in der Sandbox gesperrt) |
| Paketnamen der Abhängigkeiten unter Fedora | **offen** |
| Start der App, Login, Claude Code, Cowork | **offen** |

## Nebenbefunde

- Kommentare im `postinst` nennen `rpm-scripts.sh`, `rpm-post` und `rpm-postun`.
  Anthropic arbeitet offenbar an einem eigenen RPM. Vor jedem Umbau lohnt ein
  Blick, ob es inzwischen eines gibt.
- `gpg --verify` meldet bei der `InRelease` des Desktop-Repos »BAD signature«.
  Die Signatur passt auf den Text ohne letzten Zeilenumbruch, `Release.gpg` ist
  gültig und `apt` akzeptiert die Datei. Das Skript prüft `Release` + `Release.gpg`.
- Der Schlüssel-Fingerprint `31DD DE24 DDFA B679 F42D 7BD2 BAA9 29FF 1A7E CACE`
  stammt von downloads.claude.ai und aus dem `postinst`. Gegen die
  Anthropic-Dokumentation wurde er nicht abgeglichen.
