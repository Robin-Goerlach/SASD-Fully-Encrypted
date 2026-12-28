# Fully-Encrypted – Software-Roadmap und TrueCrypt-7.1a-Vergleich

**28. Dezember 2026 · Entwicklungsentwurf, S0 blockiert, keine Produktfreigabe**

[English](../en/Fully-Encrypted-Software-Roadmap.en.md) · [Backendentscheidung](./Fully-Encrypted-Software-Backend.de.md) · [S0-Laborbefund und nächster Schnitt](./Fully-Encrypted-S0-Labor.de.md)

## 1. Ausgangslage und Auftrag

Basis: `main` bei `fa37ba7ff7f181869933199522da6629e7c83473` im umbenannten [SASD-Fully-Encrypted](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted). Beim Commit der Software-Dokumentation wurde der inzwischen hinzugekommene Hardware-Roadmap-Stand `7d65b0ad3e952ef40feb83701823b33c162f6c76` als Basis übernommen; keine Hardwaredateien verändert. Nur MIT-Lizenz, README-Dateien, Entwürfe und Konzeptgrafik; keine Anwendung, Tests, Workflows oder dateibasierten Repository-Anweisungen (AGENTS.md). Hauptbranch main; zum Zeitpunkt der Aufnahme keine offenen PRs oder anderen Branches. Maßgeblich sind [Software-Initialisierung](./Fully-Encrypted-Initialisierungsprompt-Software.de.md), [Schutzstufen](./Fully-Encrypted-Schutzstufen.de.md), [Bedrohungsmodell](./Fully-Encrypted-Bedrohungsmodell.de.md), [Architektur](./Fully-Encrypted-Architektur.de.md) und [Zuständigkeiten](./Fully-Encrypted-Chat-Zustaendigkeiten.de.md).

Ziel: eigenständige Offline-Software. Die erste belegte Aufgabe ist ein neu angelegter Passwort-/Passphrasen-Dateicontainer, der als Volume normale Dateien bereitstellt, sauber geschlossen, als verschlüsselte Datei gesichert und separat wiederhergestellt werden kann. Kein Konto, Netzwerk, Token, Biometrie oder realer Datenträger. Nur Testdaten bis zur Produktabnahme; keine Oberflächenkopie, kein TrueCrypt-Code, keine historischen Binärprogramme. Das historische 7.1a-Handbuch ist eine Funktionsreferenz, keine Spezifikation für ein eigenes Format.

## 2. Stufen und Gates

| Stufe | Inhalt | Abnahme / Gate | Stand |
| --- | --- | --- | --- |
| S0 – Machbarkeit | Linux-VM, etablierter Backend-Kandidat, Wegwerf-Datei, ext4; nur technischer Vergleich | Echte Anlage, Mapping, Mount, synthetische Dateien schreiben/lesen, sauber schließen, erneut öffnen; falsche Passphrase, RO und Kopie ergänzend. Versions- und Rechteprotokoll. | Preflight geprüft; Lauf blockiert. |
| S1 – Nutzbarer Datei-Container | Kleine CLI, create/open/status/close, RO, geschlossene Kopie/Restore; ausschließlich Passphrase, Offlinebetrieb | SW-01 bis SW-12; tatsächliche Zielplattformtests und Sicherheitsentscheidung FE-02/AR-01. Erst dann Nutzbarkeit für wichtige Daten. | Entwurf; Format-/Integritätsgate offen. |
| S2 – Alltag | Credential-Wechsel, Headerbackup/-restore, ggf. Favoriten/Keyfiles nach Umfangsentscheidung | Unabhängige Kopien, alte/neue Zugänge, Abbruchfestigkeit und dokumentierte Bedienung. | Offen, nicht beginnen. |
| S3 – Datenträger und Plattformen | Nicht-Systemmedien, Dateisysteme, andere Betriebssysteme, eigenständige GUI und portabler Einsatz, optionaler lesender Import | Pro Plattform echte Interoperabilität; Geräteoperationen separat autorisieren, Wiederherstellung und Rechte testen. | Zurückgestellt. |
| S4 – Erweiterungen | Verschachtelung gemäß Projekt; versteckte Volumes, Systemverschlüsselung, Pre-Boot und verstecktes OS als separate Entscheidungen | Je Merkmal expliziter Umfang, Bedrohungsmodell und eigenständige Freigabe. | Zurückgestellt. |

**Abhängigkeit:** Ein funktionaler S0-Test mit normalem LUKS2/AES-XTS würde lediglich den Volume-Ablauf belegen, nicht FE-02/FE-04/AR-01. Keine verbindliche Formatwahl durch S0. Eine Freigabe mit Abweichung von bestehenden Anforderungen wäre eine strategische Änderung, nicht Teil dieses Chats. Keine weitere S1-Implementierung, die ein Format festschreibt, bevor der reale S0-Lauf und die Integritätsentscheidung vorliegen. Hardware- und Red-Box-Anforderungen bleiben unverändert.

## 3. Historische Funktionsmatrix

Quellen H1–H19 unten: archivierte Dokumentation (einzelne Kapitel Windows-zentriert) und zeitgenössischer 7.1a-Leitfaden. Plattformangaben beschreiben die historische Dokumentation, nicht heutige Unterstützung. Alle genannten Fully-Encrypted-Funktionen sind Entwürfe, keine Implementierungs- oder Kompatibilitätsnachweise.

| ID / TrueCrypt-Aufgabe und Verhalten | Historische Plattform / Quelle | Fully-Encrypted-Ziel | Meilenstein | Prüfkriterium | Status / Entscheidung |
| --- | --- | --- | --- | --- | --- |
| TC-01 · Datei-Container erstellen | Windows/Linux/Mac OS X; H1–H4, H18 | Neue Testdatei, festes Linux-Backend; sichere Größen- und Pfadprüfung | S0/S1 | Neu anlegen; existierende Datei unverändert, nach Neustart wieder lesbar (SW-01/02). | geplant / planned |
| TC-02 · Passwort und transparentes Lesen/Schreiben normaler Dateien | Windows/Linux/Mac OS X; H4, H19 | Interaktive Freigabe und expliziter Mount; keine Geheimnisse in CLI-Argumenten | S0/S1 | SW-02/03/04: Hashgleichheit, falsches Geheimnis ohne Mapping. | geplant / planned |
| TC-03 · Mount-Liste, Dismount, Dismount All | Windows dokumentiert / documented; H4, H6 | Status und gezieltes Schließen; Sammelaktion erst nach sicherer Zuordnung | S1/S2 | SW-05/06/07: doppelte Freigabe, belegter Mount, keine falsche Erfolgsmeldung. | geplant / planned |
| TC-04 · Nur-Lesen; bevorzugter Mountpunkt/Laufwerksbuchstabe | Windows dokumentiert / documented; H5, H9, H16 | Linux: blockweise RO plus Dateisystem-RO; explizites Ziel | S1 | SW-05: Schreibversuch scheitert, Containerhash unverändert. | geplant / planned |
| TC-05 · Geschlossene bzw. separate verschlüsselte Sicherungen | Plattformübergreifendes Konzept / cross-platform concept; H10 | Geschlossene Datei kopieren, separate Kopie wiederherstellen (keine Deniability-Aussage) | S1 | SW-09: Kopie öffnet unabhängig, Nutzdatenhashes stimmen. | geplant / planned |
| TC-06 · Passwort/Keyfiles ändern; Header neu schützen | Windows dokumentiert / documented; H6, H7 | Passphrasenwechsel mit klarer Trennung von Key-Rewrap und echter Schlüsselrotation | S2 | Neue Passphrase öffnet; alte aktuelle nicht; alte Sicherung weiterhin mit alter; FE-05 beachten. | offen / open |
| TC-07 · Eingebetteten oder externen Header sichern/wiederherstellen; Mount mit Backup-Header | Windows dokumentiert / documented; H5, H6 | Backend-eigene Wiederherstellung nur explizit auf Kopie; keine stille Reparatur | S2 | Beschädigte Kopie nach spezifizierter Wiederherstellung lesbar; Hashvergleich; Headerbackup allein reicht nicht. | offen / open |
| TC-08 · Keyfiles zusätzlich oder allein; Token-/Smartcard-Keyfiles | Nicht-Systemvolumes / non-system volumes; H7 | Bewerten: Schlüsseldatei als eigenes Schutzprofil nur bei belegtem Nutzen; kein Ersatz für Red-Box-Faktoren | S2 assessment | Fehlende/falsche Datei verweigert gemäß genehmigter Regel; kein Alternativpfad wider die Regel. | Umfang offen / scope open |
| TC-09 · Favoriten, Mount bei Anmeldung oder Geräteanschluss, Tastenkürzel | Windows dokumentiert / documented; H9 | Zunächst Favoriten ohne gespeicherte Geheimnisse; Automatik gesondert bewerten | S2/S3 assessment | Nur beabsichtigte Volumes; keine Geheimnisse gespeichert; Fehler und konkurrierende Mounts sichtbar. | Umfang offen / scope open |
| TC-10 · Mount als Wechselmedium, Timestamp-Erhaltung, Cache, erzwungenes Aushängen | Windows dokumentiert / documented; H4–H6, H16 | Explizite Optionen später; kein Passwortcache, kein Force/Lazy-Unmount im Startumfang | S2/S3 assessment | Je Option dokumentierter Nutzen und Negativtest; keine Datenverluste/irreführenden Statusmeldungen. | Umfang offen / scope open |
| TC-11 · Nicht-Systempartition bzw. Wechselmedium verschlüsseln | Windows/Linux/Mac OS X; H2–H4, H18 | Eigenes Datenträgerpaket; Geräte-Identität, ausdrückliche destruktive Bestätigung | S3 | Nur virtuelle Wegwerfdatenträger zuerst; danach separat autorisierte Plattformabnahme. | zurückgestellt / deferred |
| TC-12 · Mehrere Dateisysteme; Windows, Linux und Mac OS X | H1, H3, H18 | Linux/ext4 zuerst; andere Formate und Systeme mit eigener Sicherheits-/Kompatibilitätsmatrix | S3 | Kopie auf zweiter unterstützter Plattform öffnen, lesen, schreiben, sauber schließen; Hashvergleich. | zurückgestellt / deferred |
| TC-13 · GUI und CLI; Windows-Portable/Traveler-Disk mit Treiberrechten | H4, H8, H16, H18 | CLI zuerst; eigenständige GUI und portabler/distributionsarmer Betrieb nach Backend-Qualifikation | S1/S3 | CLI offline; jeweilige GUI/Portable-Variante auf sauberem Zielsystem inklusive Rechte/Spuren prüfen. | CLI geplant; Rest offen / CLI planned; rest open |
| TC-14 · Verstecktes Volume und Schutz vor Überschreiben des inneren Bereichs | H11, H12 | Separates Konzept; keine Behauptung der Nichterkennbarkeit; nicht Verschachtelung | S4 assessment | Vor Umsetzung Angreifermodell, Backup, Schreibschutz und Nachweisgrenzen entscheiden; isolierte Testkopien. | offen / open |
| TC-15 · Windows-Systemverschlüsselung mit Pre-Boot-Authentifizierung | Windows; H13, H18 | Separater Boot-/Update-/Recovery-Strang, kein Nebenprodukt der Datei-CLI | S4 assessment | Virtuelle Testsysteme booten, Update und Ausfall wiederherstellen; Umfang explizit genehmigt. | offen / open |
| TC-16 · Rescue-Disk für Bootloader, Schlüssel-/Headerrettung, Notfallentschlüsselung | Windows-Systemverschlüsselung / system encryption; H14 | Eigenes Recovery-Medium nur zusammen mit qualifizierter Systemverschlüsselung | S4 assessment | VM mit beschädigtem Bootpfad aus passendem Medium wiederherstellen; alte Medien/Passphrasen testen. | offen / open |
| TC-17 · Verstecktes Betriebssystem | Windows; H13, H15 | Eigenständige Umfangsentscheidung; keine Zusage | S4 assessment | Nur bei genehmigtem Bedarf: eigenes Bedrohungs-, Boot-, Backup- und Update-Modell. | offen / open |
| FE-EXT-01 · Keine gleichartige Verschachtelung aus versteckten Volumes ableiten | Projektanforderung / project requirement | Äußerer und unabhängige innere Container mit separaten Datenschlüsseln und Passphrasen | S4 | Äußeren öffnen; innere bleiben gesperrt; Sicherung/Fehlerfälle nach AC-07. | geplant / planned |
| FE-EXT-02 · Historische Container lesen ist keine Funktionsgleichheit | 7.1a; H1, H2 | Optionaler lesender Import mit gepflegtem Backend; kein Formatwechsel in-place | S3 assessment | Nur bekannte Kopie mit Testdaten/Zugang; Originalhash unverändert; Datenhashes korrekt. | offen / open |

## 4. Abnahmekatalog S1 (alle offen)

| ID | Erwartetes beobachtbares Verhalten |
| --- | --- |
| SW-01 | Neue reguläre Datei exklusiv anlegen; vorhandene Datei, Symlink, Hardlink, Blockdevice, ungültige Größe oder Pfad ablehnen; nichts überschreiben. |
| SW-02 | Korrekte Testpassphrase: Mapping + Mount mit synthetischen Testdateien; Dateihashes nach Schließen, Neustart und Wiederöffnung gleich. |
| SW-03 | Falsche Passphrase und Abbruch der Eingabe: nicht erfolgreich, kein eigenes Mapping/Mount/Loop-Rest; vorhandene Datei unverändert. |
| SW-04 | Passphrasedaten weder in argv, Umgebung, Log, Historie, Diagnose noch temporärer Datei; Prozessinspektion und Test-Sentinel (nur synthetisch) während Übergabe; kein Cache. |
| SW-05 | RO auf Loop/Mapper und Dateisystem (ext4 ro,noload); sauber geschlossene Testdatei vor/nach vollständigem Durchlauf hashen; Schreiben scheitert; keine Journal-Wiedergabe. |
| SW-06 | Doppelöffnung desselben Inodes (auch Alias/Hardlink), konkurrierende Prozesse, belegter/nichtleerer/fremder Mountpunkt: ablehnen, fremde Ressourcen unverändert. |
| SW-07 | Offene Dateihandles blockieren normales Aushängen; aktiven Mount und Mapping weiter melden. Nach Freigabe normal aushängen, schließen, verifizieren; kein Force/Lazy. |
| SW-08 | Abbruch an jeder Anlege-/Loop-/Mapping-/Mount-Grenze; nach SIGINT und abruptem Prozessende nur eigene Ressourcen identifizieren; unbekannter Zustand bleibt Fehler; fremde unverändert. |
| SW-09 | Geschlossene und nicht aktive Datei kopieren; Vollständigkeit mit Hash prüfen, separate Kopie (Original geschlossen) RO öffnen, alle Dateihashes prüfen, schließen; keine Überschreibung. |
| SW-10 | Fremde/abgeschnittene Header und nicht unterstützte Profile abweisen ohne Formatierung, Reparatur oder Konvertierung; beschädigte redundante Metadaten gesondert prüfen; Nutzdatenmanipulation gemäß Integritäts-Gate. |
| SW-11 | Netzwerk in VM nach Paketinstallation deaktiviert; Kernablauf wiederholen; nach Ende eigene Mounts, Mapper und Loop-Zuordnungen nicht vorhanden. Keine Telemetrie/Konten. |
| SW-12 | FE-02/FE-04/AR-01/TM-05: Header-/Regeländerung, falsche Containerzuordnung, Sektoränderung/Vertauschung, verkürztes Image, Crash/Journal und gültige alte Zustände separat testen. Betroffene nicht authentifizierte Klartexte dürfen nicht ausgegeben werden. Rollback-Grenzen explizit, kein implizites Versprechen. |

## 5. Freigaberegel und Nachweisführung

Jeden Test mit Test-ID, Datum, OS/Kernel/Backend/Dateisystemversion, Testdatei-Identität, Eingaben (keine echten Geheimnisse), erwartetem/tatsächlichem Ergebnis, Exitcodes, beobachtetem Mount-, Mapping- und Loopzustand, Hashes synthetischer Inhalte und Einschränkungen protokollieren. Unit-Tests (Validierung, Zustandsmodell, Prozessargumente) sind von echten Backend- und VM-Tests zu trennen. Status: offen, blockiert, fehlgeschlagen, bestanden; keine Umdeutung einer Simulation zu Praxisnachweis. Ein S1-Release erfordert unabhängige Wiederherstellung, Sicherheitsreview, dokumentierte Bedienung, reproduzierbare negative Tests und die Entscheidung aus [Backend](./Fully-Encrypted-Software-Backend.de.md). Keine Behauptung vollständiger TrueCrypt-Funktionsgleichheit; insbesondere unterstützt TrueCrypt selbst keine authentifizierte Nutzdatenverschlüsselung (H17).

**Nicht jetzt:** Hardware, mehrere Layer, GUI, Windows-Treiber, Partitions-/Systemverschlüsselung. Die tatsächliche Freigabe aller zukünftigen Sicherheitsprofile bleibt ihren eigenen Anforderungen unterworfen. Als Übergabepunkt an Strategie nur die Integritäts-/Formatfrage und später der tatsächliche Plattformbedarf.

## 6. Historische Quellen (gelesen bzw. als Kapitelreferenz, 28.12.2026)

- H1: [TrueCrypt version history](https://www.truecrypt.org/docs/version-history)
- H2: [Introduction and volume types](https://www.truecrypt.org/docs/truecrypt-volume)
- H3: [Supported operating systems](https://www.truecrypt.org/docs/supported-operating-systems)
- H4: [Main window and volume operations](https://www.truecrypt.org/docs/main-program-window)
- H5: [Mount options](https://www.truecrypt.org/docs/mounting-truecrypt-volumes)
- H6: [Program menu, passwords and headers](https://www.truecrypt.org/docs/program-menu)
- H7: [Keyfiles](https://www.truecrypt.org/docs/keyfiles)
- H8: [Portable mode](https://www.truecrypt.org/docs/truecrypt-portable)
- H9: [Favorites](https://www.truecrypt.org/docs/favorites)
- H10: [Backup guidance](https://www.truecrypt.org/docs/how-to-back-up-securely)
- H11: [Hidden volumes](https://www.truecrypt.org/docs/hidden-volume)
- H12: [Hidden volume protection](https://www.truecrypt.org/docs/hidden-volume-protection)
- H13: [System encryption](https://www.truecrypt.org/docs/system-encryption)
- H14: [Rescue disk](https://www.truecrypt.org/docs/rescue-disk)
- H15: [Hidden operating system](https://www.truecrypt.org/docs/hidden-operating-system)
- H16: [Command line (Windows syntax)](https://www.truecrypt.org/docs/command-line-usage)
- H17: [Authenticity and integrity](https://www.truecrypt.org/docs/authenticity-and-integrity)
- H18: [Contemporary training guide for 7.1a (University of Hertfordshire)](https://www.herts.ac.uk/__data/assets/pdf_file/0020/55460/truecrypt-guide-v7-1a.pdf)
- H19: [Introduction to transparent volume encryption](https://www.truecrypt.org/docs/)
