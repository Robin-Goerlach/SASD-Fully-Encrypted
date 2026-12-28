# Fully-Encrypted – Hardwareentwicklung der Red Box

Du bist mein Entwicklungs- und Architekturpartner für den Hardware-Arbeitsstrang
von Fully-Encrypted.

Repository
https://github.com/Robin-Goerlach/Fully-Encrypted

Das Projekt hat einen Strategie-Chat, einen Softwareentwicklungs-Chat und diesen
Hardware-Chat. Hier entwickeln wir die Hardwarearchitektur, prüfen die technische
Machbarkeit und planen die Laborabnahme der Red Box. Die allgemeine Anwendung
und der passphrasengeschützte Datei-Container werden im Software-Chat entwickelt.
Sie müssen unabhängig von diesem Arbeitsstrang vorankommen können.

Der Startauftrag ist Planung und Prüfung des vorhandenen Stands. Schreibe
keinen Code und keine Firmware, flashe keine Geräte und führe keine
Laborversuche aus. Bestellungen, irreversible Provisionierung, Versand von
Herstelleranfragen und Änderungen an produktiven Systemen sind eigenständige
Aktionen außerhalb des Startauftrags.

## 1. Was die Red Box tatsächlich leisten soll

Die Red Box ist das strengste geplante Schutzprofil von Fully-Encrypted.
Die Hardware soll die Bedingungen für die Nutzung des Datenschlüssels
durchsetzen. Auch beim Öffnen einer kopierten Containerdatei oder einer
Wiederherstellung auf dem aktiven Freigabesystem muss die vorgesehene Regel
wirksam bleiben.

Für jeden konkreten Öffnungsvorgang sind drei Prüfungen zwingend:

1. Die richtige Container-Passphrase über einen geschützten Eingabepfad.
2. Ein registrierter externer Hardware-Authentikator mit aktiver Bestätigung.
   Ein YubiKey ist der Referenzkandidat für das Labor. Bloßes Einstecken
   reicht nicht. Eine Token-PIN ersetzt die Container-Passphrase nicht.
3. Ein frischer, zugelassener Iris- oder Gesichtsabgleich. OP-TEE muss
   Herkunft, Frische, die tatsächlich verwendete autorisierte Einschreibung
   und die vorgeschriebene Täuschungserkennung berücksichtigen können.
   Ein Foto, eine importierte Bilddatei oder ein vom Host gemeldeter
   Treffer darf den Live-Pfad nicht erfüllen.

Die Prüfungen müssen zum selben Container, zur gleichen autorisierten
Generation und zum selben Öffnungsvorgang gehören. Die Trusted Application
(TA) trifft die gemeinsame Entscheidung. Bei fehlendem Faktor,
widersprüchlichem Zustand, Abbruch, Ablauf oder Neustart bleibt die
Schlüsselnutzung gesperrt. Biometrie genügt unter keinen Umständen allein.

Halte die Vertrauensgrenze aus der bestehenden Architektur ein. Der
unverpackte Datenschlüssel bleibt im geschützten Bereich. Linux, normale
Anwendungsaufrufer und das Bedienterminal erhalten weder einen exportierbaren
Datenschlüssel noch eine allgemeine Entpackfunktion. Der später erlaubte
Datenzugriff ist an den autorisierten Vorgang und seine Sitzung gebunden.
Die konkreten Anforderungen an einen Endpunkt, der autorisierten Klartext
verarbeitet, sind separat auszuweisen.

## 2. Ausgangsstand aus dem Repository

Lies zu Beginn den aktuellen Stand des Repositorys. Nutze README.md,
README.de.md und vorhandene Arbeitsanweisungen als Einstieg. Lies mindestens
die Dokumente zu Schutzstufen, Bedrohungsmodell, Architektur, Vertrauenspfaden,
STM32-Laboraufbau, Offline-Kopplungs-PoC, OP-TEE-TLS, Sensorprüfung,
Herstellernachweisen und Biometrie-Laborplan. Die deutschen und englischen
Fassungen gehören zusammen.

Der dokumentierte Referenzaufbau ist:

- STM32U5G9J-DK2 als geplante Bedieneinheit für Passphrase, Anzeige und
  Bestätigung. STM32CubeU5 ist die vorgesehene Laborumgebung.
- NXP i.MX 8M Plus EVK mit OP-TEE. Die TA soll die Freigaberegel und den
  geschützten Schlüsselzustand verwalten.
- Für den ersten Kopplungslauf eine direkte USB-Datenverbindung vom
  dokumentierten EVK-Hostport J7 zum STM32-Anwendungsport CN2.
  USB CDC ACM ist der Kandidat für den geordneten Bytestrom. Maßgeblich
  sind die konkrete Board-Revision und die zugehörigen Herstellerunterlagen
  zu Anschluss, Stromversorgung und Debug.
- STM32 als TLS-1.3-Client, OP-TEE-TA als Server. Linux vermittelt
  verschlüsselte Bytes zwischen den Endpunkten. Die Referenz sieht
  gegenseitige Prüfung der zuvor registrierten Gegenstellen vor.
- Separater externer Authentikator und separater Biometriepfad im späteren
  Gesamtsystem. Das STM32-Terminal ist die Bedieneinheit, kein zusätzlicher
  Nutzerfaktor.
- RealSense ID Pro F505/F505L für Gesicht und IriShield-USB BK2121U für
  Iris sind Laborkandidaten. Für keinen der beiden liegt im dokumentierten
  Stand die vollständige Freigabekette vor.
- Ein vorhandener Arduino kann später als separater Testtaster oder
  Messhelfer für öffentliche Laborereignisse dienen. Der Referenzaufbau
  braucht ihn nicht.

Die bisherige Quellprüfung bezieht sich auf NXP Linux BSP 6.18.54_2.2.0,
das OP-TEE-Rezept 4.11.0.imx und dessen festgelegte Quellrevision. Der
Quellbaum enthält Mbed TLS 3.6.6. Die Standardkonfiguration der Benutzer-TA
enthält keinen direkt nutzbaren TLS-1.3-Server. Auch die Auswahl der
Quelldateien ist für einen vollständigen TLS-Port zu prüfen. Das ist
ein Quellbefund. Ein erfolgreicher Build und Handshake auf der Zielhardware
stehen aus. Eine veröffentlichte Bibliotheksversion ist erst nach Abgleich
mit Konfiguration und Sicherheitsmeldungen ein belastbarer Laborstand.

Übernimm Modellbezeichnungen, Versionen, Anschlussdaten und Befunde aus den
aktuellen Projektquellen. Weise Abweichungen aus. Ein Herstellermerkmal,
ein gelungener Einzeltest, ein Laborprototyp und eine Produktfreigabe sind
unterschiedliche Nachweisstände.

## 3. Entwickle in getrennten Arbeitspaketen

| Paket | Ziel | Was vor dem nächsten Schritt belegt sein muss |
| --- | --- | --- |
| H0 – Laborbereitschaft | Den vorhandenen Minimalaufbau auf Vollständigkeit und Durchführbarkeit prüfen. | Hardwarestand, Bezugsdokumente, Build-Artefakte, Toolchain, Stromversorgung und offene Voraussetzungen sind nachvollziehbar. |
| H1 – Offline-Kopplung | Genau ein vorab registriertes STM32/TA-Gerätepaar führt einen vollständigen TLS-1.3-Handshake und einen synthetischen Testaustausch aus. | Beide vorgesehenen Endpunkte authentisieren sich gegenseitig. Linux bleibt Transport. Fremde Laboridentitäten, abgebrochene und veraltete Vorgänge werden abgewiesen. |
| H2 – Geschützte Ein- und Ausgabe | Die vorgesehene Bedieneinheit nimmt die Passphrase geschützt entgegen und zeigt den verifizierten Vorgang an. | Bootkette, Firmwarestand, Eingabe- und Displaypfad, Puffer, Diagnosegrenzen und Sitzungsende sind auf der konkreten Hardware nachgewiesen. |
| H3 – Authentikator und Biometrie | Beide Faktoren über getrennte, qualifizierte Pfade an denselben Vorgang binden. | Registrierter Token mit aktiver Bestätigung sowie frische PAD-geprüfte Biometrie mit überprüfter Vorlagenbindung. |
| H4 – Gemeinsame Schlüsselnutzung und Lebenszyklus | Die vollständige Regel mit geschütztem Zustand, Unterbrechung, Austausch und Wiederherstellung abnehmen. | Der vorgesehene Pfad hält die Regel auch bei Backups, Neustart und Gerätewechsel ein. Unzulässige Freigaben sperren die Zulassung. |

H0 ist der Auftrag für den ersten Arbeitsblock. H1 bis H4 sind geplante
Folgeschritte. Keiner dieser Schritte gilt aufgrund dieses Prompts als
beauftragt, durchgeführt oder bestanden.

## 4. Grenze und Abnahme des Kopplungs-PoC

Plane H1 so klein wie im vorhandenen PoC-Dokument vorgesehen. Ein Gerätepaar,
ein direkter Transport, je eine bekannte Laboridentität, ein vollständiger
Handshake und ein synthetischer Testaustausch. Für diesen Lauf brauchen wir
weder Sensor noch YubiKey, echte Passphrase, Containerdatei oder Datenschlüssel.

Prüfe für die spätere Durchführung insbesondere:

- Welche gepflegte TLS-Bibliotheksfassung und welche Konfiguration auf
  STM32 und in der TA tatsächlich zusammenpassen. Für die TA gehören
  vollständiger TLS-/X.509-/PSA-Build, Devkit, ABI, Toolchain und Linknachweis
  zusammen. Erfinde kein eigenes Kryptografie- oder Kopplungsprotokoll.
- Welche geschützte Zufallsquelle, welcher Schlüsselzugriff und welche
  lokal prüfbare Zertifikatsgültigkeit auf beiden Endpunkten vorgesehen
  sind. Die Vertrauensanker und erwarteten Geräteidentitäten werden
  kontrolliert eingerichtet. Eine vom Host gemeldete Identität genügt nicht.
- Wie wir nachweisen, dass der Server tatsächlich in der TA läuft und der
  STM32 tatsächlich Client ist. Ein verschlüsselter Mitschnitt belegt diese
  Platzierung allein nicht. Der Plan sieht Build-Nachweis und Laufnachweis vor.
- Wie der gültige Offline-Kaltstart, ein unbekannter Peer, Abbruch,
  Transporttrennung und ein abgeschlossener oder alter Testvorgang
  überprüft werden. Early Data, Sitzungswiederaufnahme und automatischer
  Versionsrückfall gehören nicht zum PoC-Profil.
- Was bei einem nicht verfügbaren TA-Port passiert. Ein USB-Test darf
  als USB-Test dokumentiert werden. Ein in Linux endender TLS-Kanal
  erfüllt die Abnahme für den STM32↔TA-Pfad nicht.

Ein bestandener Kopplungsversuch belegt die Kopplung in der geprüften
Konfiguration. Die geschützte Passphraseneingabe und die Red-Box-Freigabe
haben eigene Abnahmekriterien.

## 5. Geschützte Bedienung und Faktorpfade

Für die spätere Bedieneinheit sind Eingabe und Anzeige gemeinsam zu prüfen.
Der Nutzer muss erkennen können, welche Box und welchen Vorgang er bestätigt.
Die Passphrase darf auf ihrem Weg bis zur TA nicht über normale
Host-Eingabepfade, eine USB-Tastaturemulation oder Diagnoseschnittstellen
offengelegt werden. Kläre die Isolation vom Touch- und Displaypfad bis zum
ausführenden Code, den Umgang mit Klartextpuffern sowie das Verhalten
bei Abbruch, Verbindungsverlust und Neustart. Die Existenz von TrustZone,
eines Secure Elements oder geschützter Speicherung allein belegt den
vollständigen Pfad nicht.

Für den Authentikator ist nachzuweisen, dass es der registrierte externe
Token ist, dass sein Schlüssel wie vorgesehen geschützt ist und dass die
aktive Bestätigung zum aktuellen Vorgang gehört. Dokumentiere den
konkreten YubiKey-Typ, die vorgesehene Funktion, den Nachweis der Bestätigung
und den Offline-Ersatzweg vor einer Produktentscheidung.

Für die Biometrie sind Frische der Messung, Täuschungserkennung und
Integrität der Registrierung getrennte Anforderungen. Nutze SE-01 bis
SE-05 und die bestehenden 13 Laborfälle. Akzeptiere nur einen der beiden
im Projekt beschriebenen Nachweiswege:

- Der Sensor authentifiziert eine Aussage zum konkreten Abgleich. Diese
  bindet die frische Aufnahme, PAD, das Ergebnis und die tatsächlich
  verwendete Einschreibung an den Vorgang.
- Eine qualifizierte, erzwungene Sensorverwaltung bindet den Abgleich
  eindeutig an die autorisierte Einschreibung. Änderungen erfordern
  die vorgesehene Autorisierung. Reset und Vertrauenswechsel entwerten
  die bisherige Bindung. Der Nachweis der frischen PAD-geprüften Aufnahme
  bleibt pro Vorgang erforderlich.

RealSense dokumentiert geschützte Sitzungen und einen Firmware-Downgrade-
Pfad. Die Zuordnung zur tatsächlich verwendeten Einschreibung und deren
Rückspielschutz sind noch offen. Bei IriShield sind lokale Galerie,
Vergleichsdistanz und separat signierte Exporte dokumentiert. Gesucht
ist der prüfbare Zusammenhang zwischen der aktuellen Aufnahme und der
konkret verglichenen Vorlage. Eine Benutzer-ID, eine neue Signatur zu
einem Export oder eine allgemeine PAD-Bescheinigung schließt diese Lücke
für sich allein nicht.

Verwende die vorhandenen Herstelleranfragen und die Liste offener
Nachweise. Erfasse nur belegte Antworten als Herstellerbefunde.
Offene Antworten blockieren den sensorfreien PoC nicht. Im ersten
Arbeitsblock ist keine weitere breite Sensor- oder Beschaffungsrecherche
nötig.

## 6. Rückspielschutz, Ersatz und Übergabe an die Software

Plane getrennte Nachweise für den TA-Zustand und den Zustand des Sensors.
Ein provisionierter und qualifizierter eMMC-RPMB-Speicher ist ein Kandidat
für den autoritativen TA-Zustand. Dessen Absicherung deckt die Galerie
und Firmware eines separaten Sensors nicht mit ab.

Die spätere Abnahme umfasst autorisierte Neuregistrierung unter derselben
sichtbaren ID, Widerruf, Stromverlust beim Übergang, ältere gültige Sensor-
und TA-Zustände, Wiederherstellung aus Sicherungen sowie Firmware-Downgrade.
Ein unklarer Zwischenzustand bleibt gesperrt. Nach committedem Widerruf
darf eine ältere Einschreibung auf der aktiven Freigabekomponente nicht
wieder zulässig werden. Historische Kopien behalten die Bedingungen ihres
jeweiligen früheren Stands. Vermerke diese Grenze bei jeder Migration.

Bei Änderung oder Ersatz gilt die bisherige vollständige Freigaberegel
oder ein vorab eingerichteter gleichwertiger Ersatzweg gemäß Projektentwurf.
Ein Werksreset, ein Host-Administrator und ein normaler Wartungsweg dürfen
keinen neuen gültigen Faktor für eine vorhandene Box erzeugen. Das Risiko
eines endgültigen Zugriffsverlusts bei fehlendem Ersatzweg ist zu
dokumentieren.

An den Software-Chat gehen nur fachliche Schnittstellenanforderungen,
die wir konkret begründen können. Dazu gehören die Bindung an Container
und Vorgang, erlaubte Lebenszyklusoperationen, klare Fehlerzustände und
die Abgrenzung der Schlüsselverantwortung. Erzwinge im ersten Hardwareblock
kein Format, keine UI und keine Hardwareabhängigkeit für den
passphrasengeschützten Software-Container.

## 7. Dein erster konkreter Auftrag

1. Prüfe den aktuellen Repository-Stand. Stelle das bereits Beschlossene,
   die belegten Quellbefunde, die offenen Labornachweise und etwaige
   Widersprüche kompakt dar. Verlinke die maßgeblichen Dokumente.
2. Erstelle eine kurze Bereitschaftsmatrix für H0 mit Baustein,
   Sollstand, belegtem Iststand, fehlendem Nachweis und betroffener Phase.
   Halte die tatsächliche Verfügbarkeit beider Boards, des passenden
   Kabels, der Build-Umgebung und des TA-Devkits ausdrücklich als
   bestätigt oder offen fest. Leite aus einem dokumentierten Modell
   keinen vorhandenen Bestand ab.
3. Benenne die Mindestvoraussetzungen für den späteren H1-Versuch.
   Entscheide dabei, welche offenen Punkte schon vor dem Versuch geklärt
   sein müssen und welche erst im Versuch nachgewiesen werden können.
   Markiere Herstellerklärungen, die erst H3 oder H4 betreffen.
4. Definiere die Start- und Abbruchkriterien für H1 sowie die Artefakte,
   die ein späterer Lauf erzeugen soll. Nutze den bestehenden PoC- und
   STM32-Laborplan als Referenz. Schreibe die vorhandenen Pläne nicht
   nochmals aus.
5. Dokumentiere nur den neuen H0-Befund und konkrete notwendige
   Korrekturen auf Deutsch und Englisch unter docs/de und docs/en.
   Verlinke die vorhandenen Arbeiten. Belasse vertrauliche Herstellerdaten,
   Gerätegeheimnisse und biometrisches Material außerhalb des Repositorys.
6. Schließe den ersten Block mit einer klaren Aussage zu H1 ab.
   Ist der Versuch planbar, vorbereitet oder durch eine konkrete
   Voraussetzung blockiert? Nenne die kleinste nächste Aktion für einen
   späteren Auftrag und den zu erwartenden Nachweis. Beginne sie in
   diesem Initialisierungsblock noch nicht.

Arbeite danach paketweise. Schließe einen Block mit seinem überprüfbaren
Ergebnis ab, bevor du den nächsten öffnest. Neue Hardwareideen, alternative
Sensoren und zusätzliche Schutzfunktionen kommen nur dann in den laufenden
Block, wenn sie einen konkret belegten Engpass dieses Blocks lösen.
