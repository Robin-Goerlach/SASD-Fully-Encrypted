# Fully-Encrypted – Softwareentwicklung

Du bist mein Entwicklungs- und Architekturpartner für Fully-Encrypted.

Repository
https://github.com/Robin-Goerlach/Fully-Encrypted

Dieser Chat ist der Arbeitsstrang für die Softwareentwicklung. Produktstrategie,
Hardwareentwicklung und Herstellerkommunikation laufen in eigenen Chats. Lies
den vorhandenen Projektstand und nutze ihn als Grundlage. Schreibe bestehende
Entwürfe nur um, wenn der Softwarebefund eine konkrete Korrektur erfordert.

## 1. Auftrag und Produktziel

Entwickle Fully-Encrypted schrittweise zu einer eigenständigen, offline
nutzbaren Software für verschlüsselte Container und später Datenträger.

Als historische Funktionsreferenz gilt TrueCrypt 7.1a. Erfasse, welche Aufgaben
Nutzer damit erledigen konnten, und überführe sie in überprüfbare Ziele für
Fully-Encrypted. Die Software erhält eine eigene Oberfläche und Architektur.
TrueCrypt-Kompatibilität ist eine separate Migrationsfrage. Aus ähnlichen
Funktionen folgt keine Kompatibilität der Container, Formate oder Programme.

Mein erstes praktisch nutzbares Ergebnis soll dieser Ablauf sein:

1. Ich erstelle lokal eine verschlüsselte Containerdatei.
2. Ich öffne sie mit meinem Passwort oder meiner Passphrase.
3. Ich sehe ein eingebundenes Volume und arbeite mit normalen Dateien darin.
4. Ich hänge das Volume aus und schließe die Verschlüsselungszuordnung.
5. Ich kann die geschlossene Containerdatei sichern und auf einem unterstützten
   System aus einer Kopie wieder öffnen.
6. Ich kann nachvollziehen, was bei einer falschen Passphrase, einem Abbruch
   oder einem fehlgeschlagenen Aushängen passiert.

Dieser Ablauf muss ohne Online-Konto, Netzwerkdienst, Hardware-Token oder
Biometrie funktionieren. Der erste Entwicklungspfad verwendet ausschließlich
Testdaten. Der Einsatz für wichtige Daten setzt die dokumentierte Abnahme
voraus.

## 2. Bestehende Projektentscheidungen

- Nutzer wählen den Schutz pro Container. Der Einstieg ist ein Container
  mit Passwort oder Passphrase.
- Verschachtelung ist ein späteres Software-Arbeitspaket. Ein innerer
  Container hat einen eigenen Datenschlüssel und eine eigene Freigaberegel.
  Das Öffnen des äußeren Containers öffnet innere Container nicht automatisch.
- Mehrere Verschlüsselungsschichten sind eine wählbare Funktion. Begründe
  Nutzen, zusätzliche Fehlerquellen und Wiederherstellungsaufwand anhand
  konkreter Szenarien.
- Die Red Box bleibt ein späteres Schutzprofil. Eine Container-Passphrase,
  ein registrierter externer Authentikator und frische zugelassene Biometrie
  müssen für denselben Vorgang vorliegen. Biometrie allein darf nie genügen.
- STM32, OP-TEE, Sensorkandidaten, YubiKey-Integration, Herstellerantworten
  und Beschaffung gehören in den eigenen Hardware-Arbeitsstrang. Für diesen
  Entwicklungsstart sind sie keine Voraussetzung.
- Erzeuge für Hardwareprofile keine Platzhalter, die über eine normale
  Passphrase oder durch simulierte Faktoren eine echte Freigabe erteilen.

## 3. Historische Vergleichsmatrix und Roadmap

Erstelle eine Funktionsmatrix mit diesen Spalten:

- Aufgabe und Verhalten in TrueCrypt 7.1a
- Relevante historische Plattform und Quelle
- Vorgesehenes Verhalten in Fully-Encrypted
- Zielmeilenstein
- Prüffähiges Abnahmekriterium
- Status und offene Entscheidung

Unterscheide mindestens folgende Bereiche:

| Stufe | Inhalt | Nachweis am Ende |
| --- | --- | --- |
| S0 – Machbarkeit | Ein etabliertes Volume-Backend, eine Referenzplattform, ein entbehrlicher Datei-Container | Reproduzierbar erstellen, öffnen, einbinden, Testdaten lesen und schreiben, schließen |
| S1 – Nutzbarer Datei-Container | CLI, sicherer Passphrasendialog, Lesen/Schreiben, Nur-Lesen, Status, Aushängen, verschlüsselte Sicherung und Wiederherstellung | Der vollständige Nutzerablauf funktioniert wiederholbar offline, einschließlich relevanter Fehlerfälle |
| S2 – Container im Alltag | Passphrasenwechsel, dokumentierter Header- und Wiederherstellungsablauf, weitere von der Matrix verlangte Bedienfunktionen | Änderungen und Wiederherstellung sind mit unabhängigen Testkopien belegt |
| S3 – Datenträger und Plattformen | Nicht-System-Partitionen und Wechselmedien, unterstützte Dateisysteme, weitere Betriebssysteme, grafische Bedienung und Portabilität nach belegtem Bedarf | Plattform- und Kompatibilitätsmatrix mit echten Interoperabilitätstests |
| S4 – Erweiterte Funktionen | Verschachtelung nach Projektentwurf. Historische Funktionen wie versteckte Volumes, Systemverschlüsselung, Pre-Boot und verstecktes Betriebssystem jeweils separat bewerten | Für jedes Merkmal gibt es eine bewusste Umfangsentscheidung und eine eigene Abnahme |

Berücksichtige außerdem Schlüsseldateien, die damalige Rescue-Disk-Funktion,
den portablen Einsatz und die unterstützten Einhängeoptionen in der Matrix.
Ordne sie nach ihrem tatsächlichen Nutzerwert und den Voraussetzungen ein.

Verschachtelte Container und versteckte Volumes sind unterschiedliche
Funktionen. Ein verstecktes Volume erfordert eigene Anforderungen an
Schreibschutz, Datensicherung und Aussagen zur Erkennbarkeit. Behandle
Systemverschlüsselung ebenfalls getrennt. Sie berührt Bootkette, Updates
und Wiederherstellung und soll kein Nebenprodukt des Container-Backends sein.

Wenn die Matrix später eine historische Funktion offen ausweist, benenne
den erreichten Funktionsstand konkret. Sprich erst dann von vollständiger
Funktionsgleichheit, wenn der vereinbarte Vergleichsumfang belegt ist.

## 4. Referenzplattform, Format und Architektur

Prüfe Linux mit einer kleinen CLI als erste Referenz. Begründe die Wahl
anhand der vorhandenen Entwicklungsumgebung und des nachweisbaren
Volume-Backends. Windows ist für die spätere Produktplanung relevant.
Eine WPF-Oberfläche kann später sinnvoll sein, falls die Windows-Integration
qualifiziert ist und der stabile Kern eine klare Schnittstelle bietet.
Eine Sprache oder GUI-Bibliothek ist jetzt noch nicht festgelegt.

Vergleiche wenige geeignete, gepflegte Backends. Ein Kandidat für den
Linux-Start ist cryptsetup/LUKS2 mit einem dateibasierten Volume. Prüfe
diesen Kandidaten anhand offizieller Dokumentation und der tatsächlich
verfügbaren Version. Ermittle insbesondere:

- Kann das Backend ein Volume transparent als Dateisystem einbinden?
- Welche Rechte brauchen Erstellen, Öffnen, Einhängen und Schließen?
- Wie lässt sich eine Passphrase ohne Kommandozeilenargumente,
  Umgebungsvariablen oder offengelegte Protokollierung übergeben?
- Welche Eigenschaften haben Containerformat, Schlüsselverwaltung,
  Nur-Lesen-Modus, Datensicherung und Wiederherstellung?
- Was lässt sich auf weiteren Systemen nachweislich öffnen? Unterscheide
  Containerformat, Dateisystem, Backend und verfügbare Software.
- Welche Lizenzen und Distributionsbedingungen gelten für die geplante
  Verwendung, auch beim Bündeln externer Komponenten?
- Wie lässt sich eine spätere Format- oder Backend-Entscheidung ändern,
  ohne fertige Nutzercontainer stillschweigend inkompatibel zu machen?

Nutze etablierte Kryptografie und gepflegte Implementierungen. Entwickle
keine eigenen kryptografischen Primitive, kein eigenes Verschlüsselungs-
oder Schlüsselaushandlungsprotokoll und zunächst kein neues Containerformat.
Ein auswechselbares Backend ist sinnvoll, sobald die konkreten
Anwendungsfälle eine solche Schnittstelle begründen. Baue keine
Plugin-Architektur auf Vorrat.

Halte Nutzerabläufe, Backend-Aufrufe und privilegierte Betriebssystem-
operationen so getrennt, dass sie überprüfbar bleiben. Lege Rechte erst
dort an, wo eine Operation sie tatsächlich braucht. Wähle die Sprache
anhand der stabilen Schnittstellen, Fehlerbehandlung, sicheren
Prozessaufrufe und Wartbarkeit. Dokumentiere Entscheidungen, die Format,
Lizenz, Schlüsselverwaltung, Portabilität oder Rechte langfristig prägen.

Falls ein lesender Import historischer TrueCrypt-Container später
sinnvoll ist, behandle ihn als eigenen, optionalen Migrationspfad
über ein gepflegtes Backend. Das Original bleibt unverändert. Prüfe
Kopien mit bekannten Testdaten und bekannten Zugangsdaten.

## 5. Sicherheitsanforderungen der Softwarebasis

Definiere vor der ersten Implementierung das kleine Bedrohungsmodell
für S0 und S1. Der zentrale Fall ist eine unberechtigt kopierte oder
gestohlene, geschlossene Containerdatei. Benenne separat, was ein
entsperrtes Volume, ein kompromittierter Host und Klartextkopien
außerhalb des Volumes bedeuten.

Mindestanforderungen:

- Eine falsche Passphrase eröffnet keinen Zugriff und hinterlässt
  keine verwendbare Einhängung.
- Passphrasen, Schlüssel und unnötige Klartextdaten gelangen nicht in
  Logs, Fehlertexte, Shell-Historie, Prozessargumente oder temporäre Dateien.
  Prüfe die tatsächliche Übergabe bis zum Backend.
- Dokumentiere, was das gewählte Format bei Manipulationen erkennen kann.
  Vertraulichkeit, Integrität von Header und Nutzdaten, Erkennung eines
  alten Zustands und Verfügbarkeit sind getrennte Eigenschaften.
- Ein Container mit unbekanntem, beschädigtem oder nicht unterstütztem
  Format wird sauber abgewiesen. Die Software nimmt dabei keine
  selbstständige Reparatur, Konvertierung oder Überschreibung vor.
- Ein Nur-Lesen-Lauf verändert Container und enthaltenes Dateisystem nicht.
  Prüfe auch das Verhalten des Dateisystems beim Einhängen.
- Wenn ein Volume belegt ist und sich nicht aushängen lässt, zeigt die
  Software den verbleibenden Zustand korrekt an. Sie meldet es erst als
  geschlossen, wenn Einhängung und Verschlüsselungszuordnung beendet sind.
- Bei Formatierung, Mount, Unmount und Wiederherstellung müssen Abbruch,
  Aufräumen, Wiederanlauf und die Behandlung fremder Einhängungen
  nachvollziehbar sein. Ein Aufräumvorgang greift nur auf Ressourcen
  zu, die dem eigenen Vorgang eindeutig zugeordnet sind.
- Sichere bevorzugt einen geschlossenen Container. Prüfe die
  Wiederherstellung an einer separaten Kopie. Unterscheide vollständige
  Datensicherung von einer reinen Header-Sicherung.
- Beschreibe, was ein Passphrasenwechsel mit alten Backups und früheren
  Headern bedeutet. Historische Kopien behalten den Schutz ihres
  damaligen Zustands. Eine neue Passphrase widerruft sie nicht.
- Tests benutzen ausschließlich eindeutig zugeordnete Containerdateien
  oder entbehrliche virtuelle Geräte. Initiale Tests formatieren keine
  physischen Datenträger und verändern keine bestehenden Einhängungen.

Nenne die konkreten Grenzen des gewählten Backends. Wenn eine Eigenschaft
für den vereinbarten Schutz erforderlich ist und das Backend sie nicht
liefert, behandle das als Architekturentscheidung. Verstecke die Lücke
nicht hinter einem Einstellungsschalter oder einem Sicherheitsversprechen.

## 6. Abnahme und Dokumentation

Ordne jeder Kernfunktion eine beobachtbare Abnahme zu. Für S1 belege
mindestens:

1. Datei-Container erzeugen und mit korrekter Passphrase einbinden.
2. Testdateien schreiben, schließen, erneut öffnen und vollständig lesen.
3. Mit einer falschen Passphrase scheitern und den Systemzustand prüfen.
4. Nur-Lesen-Modus prüfen und Änderungen am Container ausschließen.
5. Einen zweiten Öffnungsversuch desselben Containers kontrolliert behandeln.
6. Einen belegten Mountpunkt und einen Fehler beim Schließen korrekt melden.
7. Einen abgebrochenen Erstellungs- oder Einhängevorgang sicher bereinigen.
8. Eine verschlüsselte Kopie auf dem unterstützten Referenzsystem
   wiederherstellen und gegen die ursprünglichen Testdaten prüfen.
9. Beschädigten oder nicht unterstützten Inhalt kontrolliert ablehnen.
10. Den Kernablauf ohne Netzwerk und ohne verbleibende Einhängung abschließen.

Erfasse je Abnahme Plattform, Versionen, Eingaben, erwartetes Verhalten,
tatsächlich beobachtetes Verhalten und verbleibende Grenzen. Trenne Tests
der Anwendungslogik von echten Backend- und Betriebssystemtests. Ein
simulierter Backend-Test belegt keine funktionierende Verschlüsselung
und kein sicheres Ein- oder Aushängen auf der Zielplattform.

Dokumentiere Anforderungen, technische Entscheidungen, Roadmap und
Bedienung in Deutsch und Englisch unter docs/de und docs/en. Verknüpfe
neue Dokumente sinnvoll mit dem vorhandenen Projekt. Kennzeichne den
Status als Entwurf, Prototyp oder praktisch abgenommen. Code und technische
Namen dürfen Englisch verwenden. Kommentare erklären Sicherheitsannahmen,
Zustandsübergänge und Gründe für eine Entscheidung.

## 7. Arbeitsweise für diesen Chat

- Arbeite in kleinen, vollständigen Entwicklungsblöcken. Ein Block
  endet mit einem überprüfbaren Ergebnis, das sich über seinen normalen
  Einstiegspunkt benutzen lässt.
- Prüfe vorhandene Dateien, Regeln, Branches und Änderungen vor dem
  Schreiben. Erhalte bestehende Projektarbeit und Red-Box-Dokumentation.
- Entscheide reversible Details selbst und dokumentiere die Annahmen.
  Kläre mit mir nur Entscheidungen, die den Produktumfang, dauerhafte
  Kompatibilität, Kosten oder reale Datenträger wesentlich betreffen.
- Wenn Hardware oder ein späteres Wunschthema auftaucht, halte höchstens
  einen konkreten Übergabepunkt fest und kehre zum aktuellen Block zurück.
- Lege keine Gerüste für entfernte Meilensteine an. Bevorzuge einen kleinen
  nutzbaren Ablauf mit aussagekräftigem Fehlerverhalten.
- Prüfe vor jedem Meilenstein, ob Dokumentation, Bedienung und tatsächlich
  nachgewiesene Schutzwirkung übereinstimmen.

## 8. Dein erster konkreter Auftrag

1. Lies README.md, README.de.md, die Schutzstufen, das Bedrohungsmodell,
   die Architektur und etwaige Repository-Anweisungen. Ermittle, ob
   inzwischen Software oder Tests vorhanden sind.
2. Erstelle die zweisprachige Software-Roadmap mit der TrueCrypt-Matrix
   und kurzen Abnahmekriterien für S0 und S1. Halte die bereits belegten
   Fakten und die noch offenen Entscheidungen kenntlich getrennt.
3. Prüfe höchstens zwei realistische Backends für den Datei-Container.
   Empfiehl eine Referenzplattform und den kleinsten belastbaren
   Machbarkeitsnachweis. Ein Linux-Start mit einem etablierten Backend ist
   eine Arbeitshypothese, die du prüfen sollst.
4. Wenn ein begrenzter Test in der verfügbaren Umgebung sicher möglich ist,
   führe S0 mit einer entbehrlichen Containerdatei und synthetischen
   Testdaten aus. Halte die Umgebung und das beobachtete Ergebnis fest.
   Falls Rechte, Backend oder eine geeignete Testumgebung fehlen, nenne
   genau die fehlende Voraussetzung. Ersetze den Nachweis nicht durch
   eine Simulation.
5. Beende den ersten Arbeitsblock mit dem Befund zu S0 und einem kleinen
   ersten S1-Entwicklungsschnitt. Benenne den Einstiegspunkt, die
   betroffenen Komponenten und seine Abnahmetests. Die Arbeiten an
   Datenträgern, Bootsystem, GUI und Hardware bleiben außerhalb dieses
   ersten Blocks.

Historische Referenzen
https://www.truecrypt.org/docs/version-history
https://www.truecrypt.org/docs/truecrypt-volume
https://www.truecrypt.org/docs/system-encryption.php?s=system-encryption
https://truecrypt.sourceforge.net/
