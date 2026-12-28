# Fully-Encrypted – ADR-SW-001: Volume-Backend und Sicherheitsgrenzen

**28. Dezember 2026 · Vorläufige Entscheidung für S0, kein Produktionsformat**

[English](../en/Fully-Encrypted-Software-Backend.en.md) · [Roadmap](./Fully-Encrypted-Software-Roadmap.de.md) · [S0-Labor](./Fully-Encrypted-S0-Labor.de.md)

## 1. Entscheidung und Kontext

Debian 13 amd64 in einer entbehrlichen VM, cryptsetup/LUKS2 mit genau einer neu angelegten Datei und ext4 als **S0-Referenzkandidat**. Dies passt zur SASD-Debian-Infrastruktur, besitzt etablierte Kernel-Schnittstellen und benötigt keinen eigenen Treiber. Kein Anspruch auf Windows/macOS-Unterstützung. Die zweite untersuchte Option ist VeraCrypt; keine dritte Backend-Implementierung, kein Plugin-System, kein eigenes Format oder kryptografische Primitive.

Die bestehende [Referenzstudie](../en/ENCRYPTION-SOFTWARE-REFERENCE.md) unterscheidet Integrität und Vertraulichkeit. Der entscheidende Konflikt ergibt sich aus [FE-02/FE-04](./Fully-Encrypted-Schutzstufen.de.md), [AR-01/AR-02](./Fully-Encrypted-Architektur.de.md) und [TM-05/TM-06](./Fully-Encrypted-Bedrohungsmodell.de.md). **S0 demonstriert allein Systemintegration. Die Freigabe des Produktformats und S1 für echte Daten sind blockiert.** Die Anforderungen werden nicht aufgeweicht. Die tatsächliche lokale cryptsetup- oder VeraCrypt-Version ist nicht ermittelbar, weil beide fehlen. Debian-Paketindex im Web: cryptsetup-bin 2:2.7.5-2 (B2); im Labor müssen installierte Sicherheitsupdates/Versionen erneut dokumentiert werden.

## 2. Zwei Kandidaten (Dokumentationsbefunde, keine praktischen Nachweise)

| Kriterium | cryptsetup / LUKS2 (B1–B10) | VeraCrypt (B11–B16) |
| --- | --- | --- |
| Transparentes Volume | Linux dm-crypt/Device Mapper; Datei via Loop, inneres Dateisystem unabhängig. `open` schafft Mapping, `mount` bindet ein. | Dateivolume und transparenter Mount über plattformspezifische Treiber/Mechanismen; CLI für Unix/Windows unterschiedlich. |
| Rechte | Lesen regulärer Datei bzw. Header mit normalen Dateirechten möglich; Formatierung einer regulären Datei ist versions-/Pfad-/Loop-abhängig; Loop, Mapping, Mount, Unmount und Close auf Referenz-Linux i.d.R. administrativ (CAP_SYS_ADMIN plus Gerätezutritt). | Auf Linux privilegierte Volume-/Mount-Operationen und ggf. sudo/Backend-Helfer; Windows benötigt geeigneten Treiber/Installation oder Treiberladeprivileg. Exakte Rechte pro Version zu prüfen. |
| Geheimnisübergabe | Interaktives TTY ohne Echo; bei späterer Integration dedizierte Pipe mit `--key-file -` (Bytefolge einschließlich etwaigem Zeilenumbruch beachten), keine argv/env/Datei. Formatierung per Pipe unterdrückt Sicherheitsfrage; nur auf exklusiv angelegter Datei nach eigener Bestätigung. | Interaktives Prompt oder laut B12 `--stdin` mit `--non-interactive`; erste Zeile/Locale-Semantik; niemals `--password` oder PIN in argv. Keine praktische Prüfung. |
| Schlüssel und Format | Standardisierter sichtbarer LUKS2-Header, unabhängiger Volume Key, Keyslots, KDF (Argon2id expliziter Kandidat); mehrere Keyslots sind meist alternative Freigaben, keine AND-Regel. Nur Passphrase, keine Tokens/zusätzlichen Slots für S0/S1. | Eigenes Volumeformat, Daten-/Header-Schlüssel, Passwort/KDF/PIM und Keyfiles; Format nicht LUKS-kompatibel. Keine Red-Box-Freigabe ableiten. |
| Integrität | Normales dm-crypt AES-XTS: keine kryptografische Nutzdatenauthentizität. LUKS2-Metadatenchecksummen/Redundanz erkennen gewisse Schäden, keine allgemeine gegen Angreifer authentifizierte Policy. Authentifizierte Modi mit dm-integrity sind möglich, von B3/B4 ausdrücklich als experimentell beschrieben; separat qualifizieren. | Dokumentation B14 schließt Garantie für Nutzdatenintegrität/-authentizität aus; ebenfalls keine FE-02-Erfüllung. |
| Nur-Lesen | Loop und Mapping RO, Dateisystem ebenfalls RO. ext4 braucht `ro,noload` und einen sauber geschlossenen Zustand; sonst kann Journalreplay schreiben bzw. unterdrückte Wiederherstellung inkonsistente Sicht erzeugen. | RO-Mount vorhanden; Dateisystem und unveränderte Bytes auf jeder Plattform nachweisen. |
| Sicherung | Geschlossene Datei vollständig kopieren; Headerbackup enthält nur Header/Keyslots, nicht Nutzdaten. Alte Header können mit damaliger Passphrase denselben Volume Key erschließen. | Geschlossene Datei kopierbar; eigene Header-/Recovery-Funktionen; alte Header bzw. Kopien bleiben sensibel. |
| Interoperabilität | LUKS2-Format + dm-crypt + kompatible KDF/Cipher + Dateisystem nötig. Linux zuerst; Linux-zu-Linux aus Kopie prüfen. Windows/macOS weder native Unterstützung noch Drittsoftware zugesichert. | B11 nennt Windows, macOS, Linux und weitere Systeme; gleiche Volumeformatversion und kompatibles inneres Dateisystem nötig. Das ist Kandidatenpotenzial, kein Test. TrueCrypt-Modus laut B16 in neueren Versionen entfernt; kein Migrationsversprechen. |
| Lizenz | GPL-2.0-or-later als Standardlizenz; einzelne Komponenten (u.a. Bibliothek) nach konkreten Dateien/Distribution prüfen. Separate installierte CLI statt Bündelung oder Linken; SASD-MIT-Code bleibt getrennt. | Apache 2.0 und TrueCrypt License 3.0 laut B15; gemischte Bedingungen/Marken- und Distributionsregeln erschweren Bündelung. Keine Codeübernahme. |
| Bewertung | Bevorzugt für S0: im Debian-Paketbestand, wenig Abhängigkeiten und beobachtbarer Kernelzustand. | Reserve, falls echte plattformübergreifende Dateicontainer wichtiger werden; löst Integritätsgate nicht. |

Lizenzbefund ist eine technische Vorprüfung, keine Rechtsfreigabe. Bei späterer Weitergabe von Binärpaketen müssen konkrete Versionslizenzen, Hinweise, Quellcodepflichten und ggf. Änderungen geprüft werden. Keine Drittbinärdateien im MIT-Repository ablegen. Szenario S0 nutzt außerhalb des Projekts installierte Pakete.

## 3. Sicherheitsmodell S0/S1 vor jeglicher Anwendungsimplementierung

| Fall / Schutzobjekt | Annahme, Gegenmaßnahme und verbleibende Grenze |
| --- | --- |
| Gestohlene geschlossene Datei und Backups (TM-01) | Gegner besitzt vollständige Kopien, auch frühere Generationen. Zufälliger Backend-Volume-Key, passwortbasierter Keyslot, ressourcenintensive KDF und starke Passphrase; Offline-Raten ist weiterhin möglich, UI-Sperren helfen dagegen nicht. Keine Kennwortwiederherstellung ohne gültigen Freigabeweg. |
| Veränderte Daten/Metadaten (TM-05) | Unbekanntes Format, Typ, Flags, Tokens, zusätzliche Slots, unerwartete KDF-/Größenparameter vor Freigabe kontrollieren. Headerchecksummen, Dateisystemchecks und Hashes im öffentlichen Testprotokoll sind keine Nutzdatenauthentifizierung. Normales XTS ist kein Produktformat. |
| Alter gültiger Zustand (TM-06) | Kein vertrauenswürdiger externer Versionsanker im Offline-Dateicontainer. Ein alter gültiger Zustand kann unentdeckt bleiben; auch authentifizierte Sektoren verhindern nicht automatisch Wiederholung desselben Sektors. Rollback von Integrität trennen; keine Zusage. |
| Entsperrtes Volume / kompromittierter Host (TM-08) | Kernel, Backend, RAM, Eingabe- und Klartextverarbeitung sind trusted. Root/Malware/keylogger können während Freigabe/Sitzung Zugang haben. Kein Schutz dieses Szenarios. Keine Auslagerung, Ruhezustand, Crashdump, Indexer oder Klartextexporte für Labordaten; Produktionsgrenzen gesondert untersuchen. |
| Dateiverlust, Speicherplatz, Unterbrechung (TM-10) | Vollständig reservierter Testcontainer soweit möglich; ausreichend Platz kontrollieren; explizite Zustandsermittlung; geschlossene Kopie separat prüfen; keine Wiederherstellung durch automatisches Formatieren. Nutzdatenverlust bei Löschen, zerstörter Datei oder vergessener Passphrase möglich. |
| Privilegien/Manipulation im Betrieb (TM-11) | Privilegierte Operationen erst nach Validierung und Rechteprüfung, keine generische Root-Shell/API. Absolute vertrauenswürdige Programm-Pfade, feste Argumentlisten, keine Shell-Interpolation. Unvertrauenswürdige Datei/FS nur in isolierter VM testen. |

**S0-Laborausnahme:** Nur Wegwerfdatei mit synthetischen Testdaten; die bewusst unvollständige Schutzeigenschaft ist kein erfüllter Produktanspruch. Im S0 normaler LUKS2-AES-XTS-Referenzlauf; keine Ausgabe als fertiges Fully-Encrypted-Format, kein Upgradeversprechen.

## 4. Integritätsgate und Übergabe an Strategie

1. FE-02, FE-04 und AR-01 bleiben Muss-Anforderungen. Normales LUKS2 und VeraCrypt reichen dafür nicht. Auch eine per Hash im selben untrusted Container abgelegte Prüfsumme würde das Problem nicht lösen.
2. Prüfkandidat innerhalb desselben Backends: LUKS2 mit authentifizierter Verschlüsselung/dm-integrity. B3/B4 kennzeichnen die Funktion als experimentell. Vor einer Empfehlung: konkrete gepflegte Version und Kernel, unterstützter authentifizierter Modus, Schlüssel-/Metadatenbindung, Journal/Crash, RO, Wiederherstellung, Platz-/Latenzkosten und Sektor-Replay/Transplantation untersuchen. SW-12 umfasst reproduzierbare Manipulationstests auf Kopien. Die reine Fähigkeit, einen I/O-Fehler bei verändertem Sektor zu liefern (B8), belegt nicht alle Projektanforderungen.
3. Wenn der Kandidat nicht hinreichend qualifizierbar ist, S1-Formatentscheidung stoppen und Strategie fragen: Umfang unverändert halten und anderen etablierten Ansatz separat evaluieren **oder** ausdrücklich eine neue, auf Vertraulichkeit beschränkte frühe Produktstufe beschließen. Empfehlung: bestehende Anforderungen erhalten; bis zur Klärung kein produktiver Container. Weder Rezept für eigene Kryptografie noch versteckter Schalter.
4. Eine genehmigte spätere Formatwahl erhält eine eindeutig dokumentierte Format-/Backend-/Dateisystem-Version und unterstützte Parameterprofile. Unbekannte oder nicht passende Dateien ohne Write/Conversion zurückweisen. Kein Wechsel in-place; neue Datei mit neuem Datenschlüssel anlegen, Daten aus separat autorisierter Quelle übertragen, vollständig verifizieren, alte Kopie bis bestätigtem Erfolg erhalten. Historische Kopien behalten ihre alte Freigabe; FE-05 beachten.

## 5. Architektur des kleinen S1-Schnitts (Entwurf)

- CLI: Eingaben, Passphrase-Dialog mit deaktiviertem Echo und Bestätigung bei Anlage, keine Passwortoption. Feste Kommandos, keine beliebigen Backend-Parameter. FE-01 vor Anlage: nur Passphrase, Verlustfolgen, Hinweis auf Teststatus.
- Ablaufsteuerung: Zustände absent / closed / mapped / mounted / inconsistent; Systemzustand aus Loop-/Mapper-/Mount-Identität ermitteln statt Erfolg allein aus Rückgabecode. Eine Öffnung pro Dateiidentität. Vor Formatierung nur selbst exklusiv erzeugte reguläre Datei; niemals Symlinks, fremde oder physische Geräte. Pfade gegen Ersetzung und Rennen schützen (sichere Verzeichnisse, Dateiidentität über offene Deskriptoren und erneute Prüfung direkt am privilegierten Übergang). Falls Identität nicht beweisbar, abbrechen.
- Backendadapter: wenige Operationen für LUKS2; native Werkzeuge via exec ohne Shell, keine neuen Containerheader. Für eine Anlage nur den neuen Passphrasenslot, keine Hardware- oder Token-Freigabe. Öffnen nur nach verifiziertem bekannten Profil, ohne alternative Slots/Tokens; `--disable-external-tokens` ersetzt dabei nicht die Prüfung auf interne Tokens oder Fremdheader. LUKS2 kann redundante Metadaten automatisch wiederherstellen; vor Formatvalidierung blockseitig RO und ohne Metadatenänderung untersuchen; beschädigte/uneindeutige Kopien nicht RW öffnen. Testen, ob Backend überhaupt zuverlässig eine Beschädigung vor automatischer Reparatur meldet; sonst Gate offen.
- OS-Adapter: Loopbindung, Mapperstatus, Mount/Unmount und Besitz-/Rechtezuordnung. Kein permanenter Root-Dienst. S0 bewusst in einer Admin-VM; S1 zunächst explizite Administratoroperationen, aber kein Benutzerinput als Root-Befehl. Unprivilegierte Steuerung / eng begrenzter autorisierter Helfer erst nach Sicherheitsreview; keine setuid- oder sudoers-Generalfreigabe. Mount `nodev,nosuid,noexec` für Testdaten, RO zusätzlich `ro,noload` und RO-Blockschichten; kein automount/fstab. Bei Abbruch nur nachgewiesene eigene Ressourcen in umgekehrter Reihenfolge schließen, kein force/lazy.
- Sprache noch nicht dauerhaft gewählt: Testablauf zunächst native CLI. Für kleinen Orchestrator vorläufig Python 3 (Debian verfügbar, Standardbibliothek, argv/FD-/Exitcode-Handhabung; kein pip); Prozess- und Geheimnislebenszyklus vor Umsetzung prüfen. Python kann wegen Kopien/GC keine verlässliche Nullung aller Geheimnisse garantieren; bevorzugt Backend-eigenes TTY-Prompt oder später gezielt überprüfter IPC-Pfad, keine selbst entwickelte Schlüsselverwaltung. Alternative C++ erst bei belegtem Bedarf. Keine WPF/GUI vor Plattformnachweis.

**Schließsemantik:** erst normales Unmount, danach Mapping schließen und Loop lösen/Autoclear prüfen; nur wenn alle verschwunden sind Zustand closed melden. Bei Fehler mapped/mounted/inconsistent und Handlungshinweis; keine fremden Zuordnungen entfernen. Für Sicherung zusätzlich feststellen, dass kein anderer Prozess das Image aktiv hält; die spätere Anwendung muss kooperative Sperre plus Systemprüfung halten. Unbekannter Zustand blockiert Sicherung.

## 6. Quellen (28.12.2026)


- B1: [cryptsetup project](https://gitlab.com/cryptsetup/cryptsetup)
- B2: [Debian trixie cryptsetup-bin package](https://packages.debian.org/trixie/cryptsetup-bin)
- B3: [cryptsetup(8), Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup.8.en.html)
- B4: [luksFormat(8), Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup-luksFormat.8.en.html)
- B5: [open(8), Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup-open.8.en.html)
- B6: [header backup, Debian trixie](https://manpages.debian.org/trixie/cryptsetup-bin/cryptsetup-luksHeaderBackup.8.en.html)
- B7: [LUKS2 format specification](https://gitlab.com/cryptsetup/LUKS2-docs)
- B8: [kernel dm-integrity](https://docs.kernel.org/admin-guide/device-mapper/dm-integrity.html)
- B9: [kernel ext4 mount options](https://www.kernel.org/doc/html/latest/admin-guide/ext4.html)
- B10: [cryptsetup licensing](https://gitlab.com/cryptsetup/cryptsetup/-/blob/main/README.licensing)
- B11: [VeraCrypt supported OSes](https://veracrypt.io/en/Supported%20Operating%20Systems.html)
- B12: [VeraCrypt Unix CLI](https://veracrypt.io/en/Command%20Line%20Usage%20for%20Unix.html)
- B13: [VeraCrypt volume format](https://veracrypt.io/en/VeraCrypt%20Volume%20Format%20Specification.html)
- B14: [VeraCrypt integrity limits](https://veracrypt.io/en/Authenticity%20and%20Integrity.html)
- B15: [VeraCrypt licensing](https://veracrypt.io/en/VeraCrypt%20License.html)
- B16: [VeraCrypt historical TrueCrypt compatibility](https://veracrypt.io/en/TrueCrypt%20Support.html)
- B17: [RFC 9106 – Argon2](https://www.rfc-editor.org/rfc/rfc9106.html)
