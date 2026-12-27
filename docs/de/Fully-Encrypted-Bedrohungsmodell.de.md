# Fully-Encrypted – Bedrohungsmodell

**Stand 27. Dezember 2026 · Entwurf für Architektur und Abnahme**

[English version](../en/Fully-Encrypted-Threat-Model.en.md)

## 1. Geltungsbereich und Schutzziele

Das Modell gilt für lokal entschlüsselbare Containerdateien, ihre verschlüsselten Sicherungen und ihre Entsperr-, Austausch- und Migrationsvorgänge. Es konkretisiert die [Schutzstufen und Pflichtprüfungen](./Fully-Encrypted-Schutzstufen.de.md). Vollverschlüsselung von Systemlaufwerken, Mehrbenutzerfreigaben und ein zentraler Wiederherstellungsdienst sind außerhalb dieses Entwurfs.

- **Vertraulichkeit.** Der gesperrte Container schützt Inhalte und Datenschlüssel auch bei einer vollständigen Dateikopie auf einem anderen System. Wie der Schutz durchgesetzt wird, hängt von der gewählten Freigaberegel ab.
- **Integrität und Zuordnung.** Die Anwendung prüft geschützte Inhalte und Freigabedaten vor ihrer Verwendung. Nachweise müssen zur vorgesehenen Box und zum aktuellen Vorgang gehören. Die Aktualität eines vollständig erhaltenen alten Containers ist ein eigenes Schutzziel.
- **Verfügbarkeit.** Definierte Ersatz- und Sicherungswege erhalten nach Möglichkeit den Zugriff mit der gewählten Regel. Fällt ein zwingender Faktor endgültig aus, kann der Zugriff dauerhaft verloren gehen.
- **Datensparsamkeit.** Zu schützen sind neben Klartext und Schlüsseln auch Passphrasen, biometrische Rohdaten und Vorlagen, Freigabenachweise und Registrierung. Äußere Metadaten wie Dateigröße, Zeitstempel und Existenz der Containerdatei können sichtbar sein.

## 2. Angreifer und Annahmen

| Akteur oder Ereignis | Angenommene Möglichkeiten |
| --- | --- |
| Besitzer einer Containerkopie | Verfügt über den vollständigen Inhalt der verschlüsselten Datei und möglicherweise mehrere Generationen. Kontrolliert das eigene System, kann andere Software verwenden und ist an keine Wartezeiten der Anwendung gebunden. |
| Unzuverlässiger Speicher oder Backup-Dienst | Kann gespeicherte Dateien lesen, kopieren, ersetzen, zurückhalten und löschen. Kontrolliert Zeitstempel und andere ungeschützte Metadaten. |
| Person mit teilweisem Zugriff | Kann einen externen Authentikator stehlen, die Passphrase kennen oder ein registriertes Gerät vorfinden. Das Modell betrachtet ausdrücklich auch den Besitz von zwei der drei Red-Box-Faktoren. |
| Unzuverlässiger Client, Sensor oder Eingabekanal | Kann der geschützten Komponente unzuverlässige Anfragen oder Prüfergebnisse liefern. Die Red-Box-Architektur muss die Folgen der Kompromittierung jeder betrachteten Komponente angeben. |
| Verlust, Fehler oder Unterbrechung | Gerät oder Faktor fällt aus, Backup ist unvollständig, oder ein Wechsel der Schutzstufe wird unterbrochen. |

Die kryptografischen Verfahren, Bibliotheken und geschützten Komponenten bilden Annahmen des Modells. Die Architektur muss ihre konkreten Vertrauensannahmen belegen. Ein vollständig kompromittiertes autorisiertes Endgerät während der Entsperrung oder Klartextverarbeitung, physische Zerstörung aller Kopien und Zwang gegenüber einer berechtigten Person liegen außerhalb der Schutzgarantie. Für ein bereits entsperrtes System ist die Vertraulichkeit des Klartexts von dessen Umgebung abhängig.

## 3. Datenflüsse und Vertrauensgrenzen

| Grenze | Datenfluss | Anforderung an die Architektur |
| --- | --- | --- |
| **VG-01 · Speicher → Containerleser** | Chiffrat, Formatangaben und Freigabedaten aus Dateisystem, Backup oder Import. | Alle Eingaben bis zur jeweiligen Prüfung als unvertrauenswürdig behandeln. Authentizität und Bindung an Container und Freigaberegel prüfen. |
| **VG-02 · Nutzer und Authentikator → Schlüsselfreigabe** | Container-Passphrase und frischer Nachweis des registrierten externen Geräts. | Den vorgesehenen Vorgang binden, aktive Bestätigung verlangen und die Passphrase eigenständig voraussetzen. |
| **VG-03 · Sensor und biometrische Verarbeitung → Schlüsselfreigabe** | Ergebnis über das verwendete Verfahren, die Übereinstimmung und PAD. | Die Freigabekomponente muss einem kontrollierten Sensor- und Verarbeitungspfad vertrauen können. Herkunft, Integrität und Aktualität müssen prüfbar sein. |
| **VG-04 · Schlüsselfreigabe → Klartextverarbeitung** | Freigegebenes Schlüsselmaterial oder autorisierter Zugriff darauf und anschließend Klartext. | Festlegen, welche Komponente Zugriff erhält, wann er endet und welche Daten die Plattform außerhalb des Containers ablegen kann. |
| **VG-05 · Verwaltung → Registrierung, Migration und Sicherungen** | Änderungen an Faktoren, Schutzstufen und der Zuordnung zu Container-Versionen. | Die bisherige Freigaberegel durchsetzen, Zustandswechsel konsistent halten und die Folgen für historische Kopien ausweisen. |

**Entscheidende Grenze der Red Box.** Eine Person darf auch mit vollständiger Containerkopie, eigener Software und zwei gültigen Faktoren den Datenschlüssel der aktuellen Box nicht freigeben können. Der geschützte Mechanismus muss **Container-Passphrase, registrierten externen Hardware-Authentikator und frische Iris- oder Gesichtsprüfung gemeinsam** für dieselbe Box und denselben Vorgang durchsetzen. Der Architekturnachweis muss jeden regulären, administrativen und unterstützten Wiederherstellungsweg berücksichtigen. Aufgezeichnete Hardware- oder Biometrienachweise aus einem früheren Öffnungsvorgang dürfen keinen neuen Vorgang freigeben. Ein Client, der die Prüfungen lediglich vor einer unabhängig verfügbaren Schlüsselfreigabe anzeigt, erfüllt diese Anforderung nicht.

## 4. Bedrohungen und prüfbare Gegenmaßnahmen

**Kritisch** kennzeichnet eine mögliche Verletzung der zugesagten Schutzstufe oder einen dauerhaften Datenverlust. **Hoch** kennzeichnet eine wesentliche Offenlegung, Manipulation oder Betriebsstörung. Die Einstufungen dienen der Priorisierung und sind keine Schätzungen der Eintrittswahrscheinlichkeit. FE, RB und AC beziehen sich auf die IDs im Dokument zu den Schutzstufen.

| ID | Bedrohung und Priorität | Erwartete Gegenmaßnahme und Nachweis |
| --- | --- | --- |
| TM-01 | Kopie einer gesperrten Datei oder Sicherung. Bei der reinen Passwort- oder Passphrasenstufe sind Offline-Prüfversuche möglich. **Kritisch** | FE-02 und FE-04 für gespeicherte Daten prüfen. Die Stufe Passwort oder Passphrase hängt von der Stärke des gewählten Geheimnisses und der Schlüsselableitung ab. Für hardwaregebundene Stufen die tatsächliche Abhängigkeit vom Hardware-Faktor nachweisen. |
| TM-02 | Fehlender Faktor wird durch einen alternativen Freigabe-, Verwaltungs- oder Sicherungsweg ersetzt. **Kritisch** | Alle Wege zu Datenschlüssel und wiederverwendbarem Freigabematerial erfassen. Bei Red Box je einen Faktor weglassen, während die beiden anderen gültig sind. Für alle Wege und eine kopierte Datei muss die Freigabe scheitern, auch außerhalb der normalen Oberfläche (RB-01 bis RB-06, AC-02 und AC-05). |
| TM-03 | Unberechtigtes biometrisches Ergebnis durch Foto, Videowiedergabe, unzulässigen Sensor oder unvertrauenswürdige Bildquelle. **Kritisch** | Präsentationsschutz mit Lebenderkennung und Vertrauenswürdigkeit des Erfassungspfads getrennt bewerten. Freigabefähig ist nur die konkret geprüfte Kombination aus Sensor, Software und Plattform. Ein allgemeines Signal für Benutzerverifikation kann auch eine PIN bedeuten (RB-03, RB-04, AC-03 und AC-04). |
| TM-04 | Gestohlenes Gerät, Bestätigung ohne Nutzerabsicht oder wiederverwendeter beziehungsweise vertauschter Nachweis. **Kritisch** | Registriertes externes Gerät, aktive Bestätigung und Bindung an die konkrete Box und den aktuellen Vorgang belegen. Ablehnung bei einem fremden Gerät oder bei alten oder einem anderen Vorgang zugeordneten Nachweisen prüfen (RB-02, RB-05). |
| TM-05 | Veränderte Freigabedaten, vertauschte Containerteile oder unvertrauenswürdige Formatdaten. **Kritisch** | Authentifizierte Bindung an Container, Daten und Freigaberegel prüfen. Unbekannte Formate und beschädigte oder widersprüchliche Eingaben müssen sicher scheitern. Die Integrität vor Weitergabe betroffener Klartextdaten prüfen (FE-02, FE-04, AC-06). |
| TM-06 | Rückspielen eines vollständig gültigen älteren Zustands oder Wiederauftauchen einer Kopie mit früherer Schutzstufe. **Kritisch** | Format- und Integritätsprüfung mit einem gültigen alten Stand getrennt testen. Automatische Erkennung eines Rollbacks setzt verlässliche Information über den erwarteten Stand voraus. Eine ältere gültige Kopie behält ihre damalige Regel. Bestehende Sicherungen und nötige Schlüsselrotation in der Migration berücksichtigen (FE-05, AC-08). |
| TM-07 | Freigabe des äußeren Containers legt einen noch gesperrten inneren Container offen. **Kritisch** | Unabhängige Datenschlüssel und Freigaberegeln der Ebenen nachweisen. Prüfung mit geöffnetem äußeren und gesperrtem inneren Container. Sichtbare Metadaten der inneren verschlüsselten Datei ausdrücklich erfassen (AC-07). |
| TM-08 | Klartext oder Freigabematerial bleibt in Caches, temporären Dateien, Vorschauen, Auslagerungsdateien, Ruhezustand oder Absturzabbildern. **Hoch** | Je Plattform die tatsächlich kontrollierbaren Ablagen, den Umgang mit Schlüsselmaterial und das Ende der Freigabe bei Sperren, Absturz oder Wiederaufnahme prüfen. Exporte und Kopien außerhalb des Containers als eigene Daten behandeln (VG-04). |
| TM-09 | Verlust biometrischer Rohdaten, Vorlagen oder sensibler Diagnoseinformationen. **Hoch** | Lokalen Abgleich in geschützter Komponente voraussetzen. Container, Sicherungen und Fully-Encrypted-Protokolle auf Rohbilder, Vorlagen und wiederverwendbare Nachweise prüfen (RB-08). |
| TM-10 | Faktorverlust, Sensorfehler, Fehlzurückweisung, absichtliche Sperre, Datenlöschung oder unterbrochene Migration. **Kritisch** | Geschützte Fehlerbegrenzung und Fehlerzustände prüfen. Testbare Ersatzwege verwenden weiterhin alle vorgeschriebenen Faktorarten. Eine unabhängige verschlüsselte Sicherung und eine kontrollierte Wiederherstellungsprobe adressieren Speicherverlust. Die Folgen eines dauerhaften Verlusts ohne gleichwertigen Ersatz werden vor Einrichtung ausgewiesen (FE-01, RB-07, AC-01, AC-06 und AC-08). |
| TM-11 | Nicht autorisierte Registrierung, erzwungene Herabstufung oder ungeeigneter Stand von Plattform, Anwendung oder Komponente. **Kritisch** | Änderungen an Faktoren, Identität und Schutzstufe nur nach vollständiger bisheriger Freigabe. Unterstützte Plattformstände und Herkunft der Komponenten festlegen. Aktualisierungen, Gerätewechsel und Abweichungen vom abgenommenen Stand in die Freigabeprüfung aufnehmen (FE-05, RB-03 und RB-04). |

## 5. Nachweise vor Freigabe

1. **Schlüsselpfade und Vertrauensbasis.** Eine Architekturprüfung benennt für jede unterstützte Ablage, Entsperrung, Migration und Wiederherstellung, wo Schlüsselmaterial entsteht, zur Verfügung steht und wieder gesperrt wird. Für jeden Red-Box-Pfad muss die Abhängigkeit von allen drei Faktoren anhand der Architektur und der Abnahmeprüfungen nachvollziehbar sein.
2. **Plattform und Biometrie.** Je freigegebener Kombination werden die geschützte Freigabekomponente, die zulässigen Sensoren, der nachweisbare biometrische Modus, Fehlakzeptanz, Fehlzurückweisung und PAD festgelegt und bewertet. Aktualisierungen können eine erneute Freigabe erfordern.
3. **Zustand und Wiederherstellung.** Die Nachweise umfassen kopierte Container, historische und aktuelle Sicherungen, Austauschfälle und unterbrochene Migrationen. Der Projektumfang muss festlegen, ob automatische Rollback-Erkennung angeboten wird und woher dann der vertrauenswürdige Sollstand stammt.
4. **Offene Architekturentscheidungen.** Exakte Hardware- und Plattformunterstützung, geschützter Mechanismus der Schlüsselfreigabe, Containerformat, Schlüssel- und Sitzungslebenszyklus sowie biometrische Grenzwerte werden in der Architektur festgelegt. Bis die Nachweise vorliegen, ist die Red Box ein geplanter Schutzmodus.

## Quellen

- [Fully-Encrypted – Encryption Software Reference Study](../en/ENCRYPTION-SOFTWARE-REFERENCE.md)
- [OWASP Threat Modeling Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html)
- [NIST SP 800-111 – Guide to Storage Encryption Technologies for End User Devices](https://csrc.nist.gov/pubs/sp/800/111/final)
- [NIST SP 800-63B-4 – Authentication and Authenticator Management](https://pages.nist.gov/800-63-4/sp800-63b.html), fachliche Orientierung für Authentikatoren und Biometrie im Anwendungsbereich der Netzwerkauthentifizierung.
- [W3C Web Authentication Level 3](https://www.w3.org/TR/webauthn-3/), insbesondere User Verification und Authentication Factor Capability.
