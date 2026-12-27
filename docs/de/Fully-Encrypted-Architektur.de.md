# Fully-Encrypted – Architektur und Schlüsselfreigabe

**Stand 27. Dezember 2026 · Architekturentwurf**

[English version](../en/Fully-Encrypted-Architecture.en.md)

## 1. Architekturentscheidung

Fully-Encrypted trennt Bedienoberfläche, Containerverarbeitung und Schlüsselfreigabe. Der erste Zielumfang sind lokale Containerdateien mit verschlüsselten Sicherungen. Die [Schutzstufen](./Fully-Encrypted-Schutzstufen.de.md) und das [Bedrohungsmodell](./Fully-Encrypted-Bedrohungsmodell.de.md) geben Anforderungen und Vertrauensgrenzen vor.

Für die **Red Box** ist die Zielarchitektur eine **lokale, hardwaregestützt isolierte Freigabekomponente** mit geschütztem Zustand. Sie besitzt einen nicht exportierbaren Plattformschlüssel und autorisiert selbst den Zugriff auf den Datenschlüssel. Sie prüft **Container-Passphrase, registrierten externen Hardware-Authentikator und frische Iris- oder Gesichtsprüfung gemeinsam**. Der Plattformschlüssel schützt die Freigabekomponente und ist vom externen Besitzfaktor des Nutzers getrennt. Die Referenzarchitektur sieht Offline-Entsperrung auf einer bereits eingerichteten, abgenommenen Plattform vor. Die Eignung einer konkreten Plattform bleibt nachzuweisen.

## 2. Komponenten und Zuständigkeiten

| Komponente | Zuständigkeit | Vertrauensgrenze |
| --- | --- | --- |
| Anwendung und Bedienoberfläche | Führt durch Einrichtung, Öffnen und Sperren. Steuert Import, Export und Sicherung. Zeigt die benötigten Faktoren und den Zustand an. | Eine Erfolgsmeldung der Oberfläche ist kein Freigabenachweis. Die Anwendung empfängt bei der Red Box nur sitzungsgebundenen Zugriff auf freigegebene Daten. |
| Container-Ein-/Ausgabe | Liest und schreibt versionierte Containerdaten. Begrenzt Aufwand und Eingabegrößen vor teuren Operationen. Koordiniert versionierte Schreibvorgänge. | Dateien, Header, Sicherungen und importierte Daten gelten bis zur Prüfung als unvertrauenswürdig. |
| Schutzregel und Schlüsselverwaltung | Bindet Freigaberegel, Container-Identität, schlüsselbezogene Generation und zugelassene Faktoren an den Datensatz. Verwaltet Anlage, Sperre und Änderungen. | Für die Red Box liegt der verbindliche Teil der Regel und des Registrierungszustands in der geschützten Freigabekomponente. |
| Geschützte Freigabekomponente | Kontrolliert den Plattformschlüssel, prüft die Faktoren und führt die autorisierte Entschlüsselung aus oder delegiert sie innerhalb derselben abgenommenen Vertrauensgrenze. | Isoliert vom normalen Anwendungsprozess. Unverpackte Datenschlüssel und wiederverwendbares Freigabematerial verlassen diese Grenze nicht. |
| Externer Hardware-Authentikator | Erbringt mit einem registrierten, nicht exportierbaren Schlüssel einen frischen Besitznachweis und verlangt eine aktive Bestätigung. | Sein Nachweis gilt für den vorgesehenen Vorgang. Anmeldung oder bloße Berührung ohne gültigen Nachweis genügt nicht. |
| Biometrische Komponente | Erfasst ein frisches Iris- oder Gesichtsmerkmal, prüft Übereinstimmung und Präsentationsangriffe einschließlich Lebenderkennung. | Der Abgleich erfolgt lokal und geschützt. Rohbilder und Vorlagen bleiben im zugelassenen biometrischen System. |
| Kryptografische Bibliotheken und Plattformdienste | Stellen etablierte Schlüsselableitung, authentifizierte Verschlüsselung, Schlüsselverpackung und sichere Zufallsquellen bereit. | Mit gepflegten Bibliotheken und dokumentierten Plattformmechanismen. Verfahren, Parameter und Dateiformat werden separat spezifiziert. |

## 3. Container und Schlüsselpfade

**AR-01 · Datenpfad.** Jede Containerebene besitzt einen unabhängig erzeugten Datenschlüssel. Die Datenverschlüsselung authentifiziert mindestens die für das Lesen maßgeblichen Daten, ihre Zuordnung zum Container und die relevanten Formatinformationen. Die spätere Formatspezifikation legt fest, wie Reihenfolge, Zugehörigkeit und Vollständigkeit von Datenblöcken überprüft werden. Ein Leser gibt nur erfolgreich authentifizierte Bereiche unter der vorgesehenen Lesesemantik frei. Verschachtelte Container behalten getrennte Schlüssel und Freigaben.

**AR-02 · Freigabepfad.** Beim Passwort- oder Passphrasenprofil wird die Verpackung des Datenschlüssels über eine passwortbasierte Schlüsselableitung abgesichert. Argon2id nach RFC 9106 ist der bereits benannte Kandidat. Hardwaregebundene Profile verwenden eine geschützte Freigabe mit obligatorischer Container-Passphrase und registrierter Hardware. Wenn Biometrie für dieses Profil vorgeschrieben ist, muss der geschützte Pfad auch sie verbindlich durchsetzen. Die konkrete Integration muss die gesamte Regel nachweislich durchsetzen.

**AR-03 · Schlüsselverpackung der Red Box.** Der geschützte Bereich erzeugt und verwaltet den Datenschlüssel und schützt seine persistente Darstellung mit einem an diesen Bereich gebundenen Schlüssel. Die Box-Datei erhält Chiffrat, authentifizierte Freigabemetadaten und den verpackten Schlüssel. Die geschützte Komponente hält den verbindlichen Bezug zwischen Box, Generation, zugelassenen Faktoren und Freigaberegel. Sie prüft die Container-Passphrase über einen geschützten, boxbezogenen Prüfzustand mit geeigneter Schlüsselableitung. Alle drei Faktorprüfungen sind Voraussetzung für jede Nutzung des verpackten Schlüssels. Beliebige Anwendungsaufrufer erhalten weder eine allgemeine Entpackfunktion noch einen exportierbaren Datenschlüssel. Die Datei enthält keinen separat nutzbaren Passphrasen-Prüfwert und keinen Freigabeweg allein per Passphrase.

## 4. Einrichtung und Entsperrung der Red Box

| Schritt | Verbindliches Verhalten |
| --- | --- |
| **AR-04 · Ersteinrichtung** | Die geschützte Komponente prüft, dass Plattformstand und Geräte zugelassen sind, registriert die Faktorzuordnungen und bindet sie an die Box. Die App weist vor der Bestätigung auf Gerätebindung und dauerhaften Zugriffsverlust hin. Die Box wird erst übernommen, nachdem die vollständige Freigabe im vorgesehenen Pfad geprüft wurde. Ein bei der Einrichtung gewählter Ersatzweg wird ebenfalls unter der vollständigen Regel geprüft. |
| **AR-05 · Vorgang binden** | Die Komponente prüft die autorisierten Container- und Freigabedaten und eröffnet einen frischen, kurzlebigen Vorgang. Dieser ist an Box, schlüsselbezogene Generation, Freigaberegel, Zweck und anfragende Sitzung gebunden. Öffnen und administrative Änderungen sind getrennte Zwecke. |
| **AR-06 · Faktoren prüfen** | Die Komponente prüft die frisch eingegebene Container-Passphrase über einen zugelassenen Eingabepfad, den aktuellen Besitznachweis mit aktiver Bestätigung und das frische Ergebnis der registrierten Iris- oder Gesichtserkennung. Sie prüft Herkunft, Methode, Bindung und Aktualität der Nachweise. Eine Plattform-PIN oder ein generisches Signal für Benutzerverifikation kann eine vorgeschriebene Biometrie nicht erfüllen. Ein Hardware-Authentikator darf zusätzlich eine eigene PIN zum Aktivieren verlangen. |
| **AR-07 · Autorisierte Sitzung** | Erst nach vollständiger Prüfung verbraucht die Komponente den Vorgang und erlaubt über eine anfragende, authentifizierte Sitzung den vorgesehenen Zugriff. Zeitlich begrenzte sitzungsgebundene Zugriffsmöglichkeiten ersetzen die Ausgabe des Datenschlüssels. Sperre, Abbruch, Fristablauf oder Unterbrechung der vertrauenswürdigen Sitzung beenden die Freigabe. Wiederaufnahme nach Sperre oder Neustart erfordert einen neuen vollständigen Vorgang. |
| **AR-08 · Fehler und Zähler** | Fehlende oder widersprüchliche Nachweise und nicht zugelassene Plattformen lassen die Box gesperrt. Die Red Box bietet in diesen Fällen keine Freigabe mit geringerer Schutzstufe an. Fehlversuche werden an der geschützten Grenze begrenzt. Eine neu gestartete Anwendung oder eine kopierte Datei darf den maßgeblichen Zähler nicht zurücksetzen. Diagnoseinformationen enthalten weder Geheimnisse noch wiederverwendbare Nachweise. |

Die Plattformqualifikation muss den gesamten Weg vom Passphraseneingang und vom biometrischen Sensor bis zur Schlüsselnutzung abdecken. Eine Webcam kommt infrage, wenn die konkrete Kombination Sensor, Verarbeitung, Plattform und geschützte Freigabe sowohl PAD als auch einen verifizierbaren Erfassungspfad bietet. Ein generisches WebAuthn-Signal für Benutzerverifikation kann zum Beispiel auch aus einer PIN-Prüfung stammen. Hardwaregestützte Schlüssel mit Plattform-Authentisierung sind Kandidaten für Bausteine. Die vollständige Drei-Faktor-Regel muss für die Gesamtintegration belegt werden. Eine autorisierte Anwendung sieht den angeforderten Klartext. Ein vollständig kompromittiertes autorisiertes Endgerät während der Klartextverarbeitung liegt außerhalb der zugesagten Schutzgrenze.

## 5. Sicherung, Ersatz und Migration

- **Backup und Restore.** Die Sicherung enthält den verschlüsselten Container einschließlich seiner Freigabemetadaten. Die Architekturspezifikation muss benennen, welcher geschützte Plattformzustand für die Wiederherstellung zusätzlich verfügbar sein muss. Eine Rücksicherung auf derselben betriebsfähigen, eingerichteten Freigabekomponente verlangt die vollständige Regel der gesicherten Version. Die Containerdatei allein überträgt das Vertrauen in den Plattformschlüssel nicht auf ein neues Gerät.
- **Ersatz einzelner Faktoren.** Ein vorab registrierter Ersatz-Authentikator oder ein alternatives abgenommenes biometrisches Verfahren kann seine Faktorart erfüllen. Auf demselben Freigabesystem werden beim Entsperren alle drei Faktorarten weiter verlangt. Eine nachträgliche Registrierung oder ein Wechsel der Passphrase erfordert einen eigenen Vorgang mit vollständiger bisheriger Freigabe.
- **Ausfall der Freigabekomponente.** Die Red Box ist im Referenzentwurf an eine eingerichtete Freigabekomponente gebunden. Ein Gerätewechsel mit intakter Quellkomponente braucht eine vollständige Freigabe und eine zugelassene Zielkomponente mit vollständiger, überprüfter Regel. Die Zielversion wird mit neuem Datenschlüssel geschrieben und erst nach vollständiger Prüfung übernommen. Ein Wiederherstellungsweg für den Totalausfall der Quellkomponente kommt erst infrage, wenn eine vorab eingerichtete unabhängige Freigabekomponente gleichwertig geschützt werden kann und der gesamte Ersatzweg geprüft ist. Ohne einen solchen Weg führt dauerhafter Ausfall der gebundenen Komponente zum Verlust des Zugriffs.
- **Versionen und Widerruf.** Änderungen an Faktoren und Schutzstufen werden als konsistente neue Generation vorbereitet. Sobald ein früherer Weg den bisherigen Datenschlüssel noch erschließen könnte, verwendet die neue Generation einen unabhängigen Datenschlüssel und verschlüsselt die Daten neu. Bei einem Abbruch muss ein gültiger Stand verfügbar bleiben. Historische Kopien behalten die damalige Regel. Geschützter Registrierungs- und Versuchszustand muss gegen Rücksetzen geschützt sein. Eine automatische Erkennung älterer gültiger Containerstände über unabhängige Geräte hinweg setzt einen vertrauenswürdigen Sollstand voraus und bleibt gesondert zu entscheiden.

## 6. Architekturabnahme und offene Entscheidungen

| ID | Erwarteter Nachweis vor Produktfreigabe der Red Box |
| --- | --- |
| VA-01 | Alle Schlüsselpfade einschließlich Verwaltung, Sicherungen und Ersatz sind erfasst. Bei vollständiger Containerkopie und zwei gültigen Faktoren scheitert jeder Pfad ohne den dritten Faktor, auch außerhalb der normalen Oberfläche. |
| VA-02 | Der verpackte Datenschlüssel lässt sich ausschließlich über die geschützte Regel nutzen. Der Anwendungsprozess erhält weder einen Datenschlüssel noch dauerhaft nutzbares Entpackmaterial. |
| VA-03 | Passphrase, aktiver Besitznachweis und frische Biometrie sind an denselben Vorgang gebunden. Falsche, fehlende, abgelaufene und einem anderen Vorgang zugehörige Nachweise führen zur Sperre. |
| VA-04 | Der zugelassene Erfassungspfad lässt Herkunft und Methode prüfen und erfüllt die festgelegten PAD-, Fehlakzeptanz- und Fehlzurückweisungskriterien. Eine PIN allein führt bei fehlender Biometrie zur Sperre. |
| VA-05 | Sperren, Abbruch, Neustart und Zeitablauf beenden die Freigabe. Versuchszähler und Registrierungszustand behalten ihre Bedeutung bei Neustart und zulässiger Wiederherstellung. |
| VA-06 | Backup und Ersatz werden mit vollständiger Regel geprüft. Migration, Geräteverlust und Unterbrechung zeigen den dokumentierten Zustand. Eine frühere Containerkopie unterliegt ihrer damaligen Freigaberegel. |
| VA-07 | Je Plattform sind die Vertrauensgrenzen einschließlich Klartextverarbeitung, zulässige Plattformstände, Ausgabewege und Grenzen bei kompromittierter Umgebung dokumentiert. |

Vor der Implementierung der jeweiligen Schutzstufe sind insbesondere die Qualifikation einer isolierten Freigabekomponente, die geschützte Eingabe und Identitätsbindung, der lokale Nachweis des externen Authentikators, die biometrische Plattformanbindung, das Containerformat und das Speicher- und Sitzungsmodell zu entscheiden. Die Bau- und Prüfreihenfolge ist zuerst Containerkern mit Passwort- oder Passphrasenprofil und überprüfter Wiederherstellung, danach qualifizierte hardwaregebundene Profile und schließlich die Red Box nach Erfüllung der Freigabekriterien. Diese Reihenfolge beschreibt Architekturabhängigkeiten. Die Red Box bleibt ein Entwurf, solange eine geeignete Kombination aus Hardware, Plattform und Erfassungspfad nicht nachgewiesen ist.

## Quellen

- [NIST SP 800-57 Part 1 Rev. 5 – Recommendation for Key Management](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final)
- [RFC 9106 – Argon2 Memory-Hard Function](https://www.rfc-editor.org/rfc/rfc9106.html)
- [RFC 5116 – An Interface and Algorithms for Authenticated Encryption](https://www.rfc-editor.org/rfc/rfc5116.html)
- [NIST SP 800-63B-4 – Authentication and Authenticator Management](https://pages.nist.gov/800-63-4/sp800-63b.html), fachliche Orientierung für Authentikatoren und biometrische Prüfung.
- [W3C Web Authentication Level 3](https://www.w3.org/TR/webauthn-3/), insbesondere User Verification und Authentication Factor Capability.
- [Android Open Source Project – Hardware-backed Keystore](https://source.android.com/docs/security/features/keystore), Beispiel für hardwaregeschützte und authentisierungsgebundene Schlüsseloperationen.
