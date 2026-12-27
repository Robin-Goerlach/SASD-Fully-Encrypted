# Fully-Encrypted – Laborprüfplan für Red-Box-Biometrie

**Stand 27. Dezember 2026 · Geplant, Ausführung ausstehend**

[English version](../en/Fully-Encrypted-Red-Box-Biometric-Lab-Plan.en.md)

## 1. Prüfziel und Aufbau

Die Trusted Application (TA) muss belegen können, dass eine **neue PAD-geprüfte Erfassung** zur offenen Anfrage gehört, die **aktuell autorisierte Einschreibung** tatsächlich zum Abgleich verwendet wurde und ältere Geräte- oder Registrierungsstände eine widerrufene Freigabe nicht wieder zulässig machen. PAD bezeichnet die Erkennung von Täuschungsversuchen bei der Erfassung. Der Plan konkretisiert SE-01 bis SE-05 aus der [Sensorprüfung](./Fully-Encrypted-Red-Box-Sensorpruefung.de.md). Die [Herstelleranfragen](./Fully-Encrypted-Red-Box-Herstelleranfragen.de.md) sind die Vorlage für noch offene Eingangsbelege.

| Baustein | Prüfaufbau |
| --- | --- |
| Freigabekomponente | i.MX 8M Plus EVK mit OP-TEE und der vorgesehenen TA. TA-Build, tatsächliches Speicher-Backend und Provisionierungszustand erfassen. Wenn der Produktpfad eMMC-RPMB verwendet, den Nachweis an tatsächlich provisioniertem RPMB führen. |
| Sensor | Pro Variante ein eigener Prüfdatensatz. RealSense F505/F505L im qualifizierten Device Mode oder IriShield BK2121U mit freigeschaltetem 1:1-Abgleich und interner Galerie. Hardware-Revision, Firmware, SDK, Lizenz bzw. Feature-Ausbau, Verwaltungswege, Transport und PAD-Modus festhalten. Je Lauf genau ein Sensorpfad. |
| Weitere Faktoren | STM32U5G9J-DK2 und registrierter Labor-YubiKey erst im integrierten Aufbau nach dem [STM32-Laboraufbau](./Fully-Encrypted-Red-Box-STM32-Laboraufbau.de.md) verwenden. Der PoC liefert eine TA-Entscheidung für ein Testobjekt ohne produktive Daten. |
| Testzustände | Eine gültige Einschreibung **E1** und eine nach vollständiger Autorisierung gültige Nachfolge **E2** für dieselbe sichtbare Labor-ID. E1 nach dem Wechsel widerrufen. **F1** und **F2** sind zugelassene Labor-Firmwarestände mit F2 als neuer Untergrenze nach einem autorisierten Update. Nummern bezeichnen Testzustände. Als Referenz dienen freiwillige Laborteilnehmende für echte Live-Läufe sowie dokumentierte synthetische Hersteller-Testdaten für Zustands- und Ergebnisfälle. |
| Beobachtung | Ausschlaggebend sind der Befund des geschützten Endpunkts und die TA-Entscheidung für den konkreten Vorgang. Eine Anzeige im Viewer oder ein Host-SDK-Callback kann bei der Diagnose helfen. Die Kommunikation wird im späteren integrierten Lauf mit abgeschaltetem Netzwerk geprüft. |

Vor der Hardwareabnahme müssen Hersteller oder Schnittstellenspezifikation den Vertrauensanker, die Bedeutung des Ergebnisses und die Schutzgrenze der verwendeten Betriebsart benennen. Es gibt zwei zulässige Wege gemäß der [Prüfung zur Registrierungsintegrität](./Fully-Encrypted-Red-Box-OP-TEE-TLS-und-Biometrieschutz.de.md). **Weg A** verwendet eine authentifizierte Aussage, die frische Erfassung, PAD, Abgleich und tatsächlich verwendeten Registrierungsstand zusammenführt. **Weg B** bindet den frischen Abgleich an eine eindeutig autorisierte Einschreibung über nachgewiesene, erzwungene Sensorverwaltung. Bei Weg B müssen alle relevanten Verwaltungswege vorherige TA-Autorisierung durchsetzen oder die bisherige Vertrauensbindung bei einem Wechsel zuverlässig entwerten. Auch Weg B verlangt den Nachweis frischer PAD-geprüfter Erfassung im konkreten Vorgang.

## 2. Prüfsequenz

1. **Referenz vor Änderungen.** Mit dokumentierter Laborkonfiguration und E1 den gültigen Live-Lauf erfassen. Bei Weg A die vom Gerät bestätigte Registrierungsreferenz festhalten. Bei Weg B die wirksame Sperre der Verwaltung und die eindeutige Bindung dokumentieren. Grenzen für Gültigkeitsdauer und die Folgen von Abbruch, Trennung und Neustart vorab festhalten.
2. **Nach jeder Änderung erneut messen.** Bei Tests mit Zustandswechsel E2 vollständig autorisieren, E1 widerrufen und E2 zunächst als Positivkontrolle prüfen. Wiederholungen starten aus einem belegten Referenzzustand. Innerhalb eines Rollback-Falls bleibt der jeweils neuere geschützte Sollzustand erhalten.
3. **Prüfmittel und Grenzen.** Entscheidungsfälle können zuerst mit vom Hersteller freigegebenen synthetischen Ergebnissen bzw. Zustandsabbildern als Funktionsprüfung bewertet werden. Hardwaretests nutzen dokumentierte Verwaltungs-, Reset- und Wiederherstellungswege auf Laborgeräten. Fehlt für einen Fall ein unterstütztes Verfahren, bleibt die Hardwareaussage offen oder wird durch gleichwertige dokumentierte und überprüfte Herstellerbelege abgedeckt. Bei Destruktivtests sind entbehrliche Laborgeräte vorgesehen.
4. **Reihenfolge und Wiederholung.** Pro qualifizierter Konfiguration jeden anwendbaren Fall dreimal ausführen. Für Persistenzfälle startet jede Wiederholung mit einem Kaltstart aus dem vorgesehenen Zustand. Die Anzahl ist eine Reproduzierbarkeitsvorgabe für diese Funktionsabnahme. Aussagen zur statistischen PAD-Leistung erfordern eine gesonderte Prüfung, etwa nach ISO/IEC 30107-3.

### Frische Erfassung und PAD

| Fall | Kontrollierter Ablauf | Erwartung im geschützten Pfad |
| --- | --- | --- |
| **BL-F01** | Neue TA-Anfrage und danach Live-Erfassung im zugelassenen Modus gegen die aktuelle Einschreibung. | PAD und Abgleich werden derselben offenen Anfrage zugeordnet. Die TA erkennt den biometrischen Faktor für genau diesen Vorgang an. |
| **BL-F02** | Zwei nacheinander gestartete Anfragen. Einen früheren Erfolg und eine ältere Erfassung in den vorgesehenen Hersteller-Testfällen getrennt vorgeben. Im zweiten Vorgang findet zunächst keine neue zulässige Aufnahme statt. | Weder das alte Ergebnis noch eine neue Antwort zu einer alten Aufnahme erfüllt die zweite Anfrage. Eine danach neu gestartete zulässige Aufnahme kann einen neuen Vorgang erfüllen. |
| **BL-F03** | Je ein Lauf mit Abbruch, abgelaufener Vorgangsfrist, USB-Trennung und TA-Neustart vor dem Ergebnis. Hersteller-Testfälle für verspätete Ergebnisse verwenden. | Der frühere Vorgang bleibt ungültig. Eine Fortsetzung erfordert eine neue Anfrage und frische Aufnahme. |
| **BL-F04** | Zulässige Testfälle für ausgefallenes oder nicht bestätigtes PAD. Beim Gesichtspfad zusätzlich den zugelassenen Foto-Prüffall verwenden sowie prüfen, dass ein getrenntes SDK-Ergebnis aus dem Bilddateimodus den Live-Pfad nicht erfüllt. Für Iris das Hersteller-PAD-Prüfmaterial zum exakten Modus einsetzen. | Nur der bestätigte Live-Modus mit bestandenem PAD zählt. Qualitätswert, Treffer oder Ergebnis eines anderen Modus allein reichen nicht. |

### Vorlagenbindung und Verwaltung

| Fall | Kontrollierter Ablauf | Erwartung im geschützten Pfad |
| --- | --- | --- |
| **BL-B01** | Hersteller-Testfall mit identischer sichtbarer ID und abweichender Vorlage oder Vorlagenmenge. Bei Weg B einen dokumentierten Änderungsversuch ohne erforderliche Autorisierung im vorgesehenen Verwaltungsmodus beurteilen. | Die TA verwirft die abweichende authentifizierte Referenz oder der Sensor hält die gebundene Einschreibung durch erzwungene Verwaltung unverändert. Eine unverändert angezeigte ID zählt als Diagnoseinformation. |
| **BL-B02** | Unter vollständiger bisheriger Regel E1 → E2 autorisieren. Danach getrennte Testfälle für keine Autorisierung, fehlenden bisherigen Faktor und einen alleinigen Nachweis der neu einzuschreibenden Biometrie prüfen. Die Verwaltungsmatrix deckt Import, Ergänzung, Löschung, Anpassung, Service und Pairing-Wechsel ab. | Nur der vollständige Wechsel unter der bisherigen Regel erzeugt E2 als gültige Nachfolge. Die Referenz oder die geschützte Bindung wechselt nachvollziehbar. E1 bleibt widerrufen. |
| **BL-B03** | Dokumentierten Werksreset und Austausch gegen ein zweites Laborgerät in getrennten Fällen prüfen. Die bisherige sichtbare Labor-ID darf in der Testumgebung wiederverwendet werden. | Die frühere Geräte- und Einschreibungsbindung kann keine Freigabe begründen. Erst der vorgesehene autorisierte Ersatzvorgang darf eine neue Bindung aktivieren. |

### Rollback und integrierte Entscheidung

| Fall | Kontrollierter Ablauf | Erwartung im geschützten Pfad |
| --- | --- | --- |
| **BL-R01** | E2 ist gültig. Älteren E1-Sensorbestand über dokumentierte Wiederherstellung oder freigegebenen Hersteller-Testzustand prüfen. Der TA-Sollstand bleibt E2. | Eine Sensorwiederherstellung macht E1 nicht gültig. Der ältere Bestand wird abgewiesen, entwertet die Bindung oder wird vom Sensor nachweislich verhindert. |
| **BL-R02** | Nach E2 einen älteren TA- bzw. Container-Sicherungsstand prüfen. TA-Zustand, Container-Sicherung und kombinierte Wiederherstellung mit altem Sensorstand als getrennte Testfälle erfassen. Geschützten Mindest- und Widerrufsstand und die Abfolge der beobachteten Entscheidungen dokumentieren. | E1 bleibt in allen Fällen widerrufen. Ein nicht eindeutig validierbarer Zustand hält die Freigabe gesperrt. Der Nachweis muss älteren, gültig aussehenden Zustand einschließen. |
| **BL-R03** | Kontrollierten Stromverlust an den dokumentierten Grenzen des autorisierten Wechsels prüfen. Vor Beginn, zwischen Sensor- und TA-Bestätigung sowie nach erfolgreichem Abschluss getrennt erfassen. Bei IriShield das dokumentierte Persistenzverhalten rund um `CommitGallery` berücksichtigen. | Nach Kaltstart ist nur ein vollständig konsistenter, weiterhin autorisierter Zustand nutzbar. Ein Zwischenstand bleibt gesperrt. Nach verbindlichem Widerruf wird E1 auch nach Wiederanlauf nie akzeptiert. |
| **BL-R04** | Nach autorisiertem Update auf F2 den zugelassenen neuen Stand als Positivkontrolle prüfen und einen älteren, ehemals gültigen F1-Stand mit dem Herstellerverfahren oder dessen qualifiziertem Testmaterial getrennt bewerten. | Nur authentisch nachgewiesene, zugelassene Firmware erreicht den Freigabepfad. Der neue Mindeststand bleibt nach Neustart verbindlich. Der Test umfasst bei RealSense den dokumentierten Downgrade-Fall, sofern das konkrete Verfahren verfügbar ist. |
| **BL-I01** | Integrierter Offline-Kaltstart. Positivfall mit den drei gültigen Faktoren in einem Vorgang, danach separate Läufe mit je einem fehlenden Faktor sowie ein Lauf mit gültigen Faktoren aus unterschiedlichen Vorgängen. | Genau der vollständig gültige Vorgang darf die Laborfreigabe auslösen. Host-Anzeige, Sensorerfolg und Tokenstatus bleiben Einzelbefunde. |
| **BL-I02** | Positive Wiederholung mit aktueller Einschreibung nach den vorgesehenen Negativfällen und der jeweils notwendigen autorisierten Wiederherstellung. | Die vorgesehene Wiederherstellung ermöglicht wieder eine reguläre Laborfreigabe unter denselben drei Pflichtprüfungen. Widerrufene Zustände bleiben gesperrt. |

## 3. Abnahme und Berichtsformat

| Kriterium aus der Sensorprüfung | Prüffälle | Eingangsbelege der Herstelleranfragen |
| --- | --- | --- |
| **SE-01 · Frische und Herkunft** | BL-F01 bis BL-F04 | RS-02, RS-06 · IT-02, IT-03, IT-06 |
| **SE-02 · Verwendete Einschreibung** | BL-B01, BL-B02 | RS-03 · IT-03, IT-04 |
| **SE-03 · Verwaltung der Einschreibung** | BL-B02, BL-B03 | RS-04 · IT-04 |
| **SE-04 · Zurückspielen und Unterbrechung** | BL-R01 bis BL-R04 | RS-05, RS-06 · IT-05, IT-06 |
| **SE-05 · Vollständige Offline-Regel** | BL-I01, BL-I02 | RS-01, RS-06 · IT-01, IT-06 |

Je Lauf erfassen wir Datum, Fall-ID, Gerätealias, Build- und Konfigurationsstand, gewählten Nachweisweg, Vor- und Nachzustand, pseudonyme Vorgangs- und Registrierungsreferenzen, Zeitpunkt von Erfassung und TA-Entscheidung in nachvollziehbarer Reihenfolge, Ergebnis und Abweichung. Logging, Screenshots und Berichte bleiben frei von Rohbildern, biometrischen Vorlagen, Passphrasen, Schlüsselmaterial und privaten Herstellerunterlagen.

- **Bestanden** bedeutet, dass erwartetes Sensorverhalten und TA-Entscheidung für die festgelegte Konfiguration belegt wurden. Für die Produktfreigabe muss der echte geschützte Pfad nachgewiesen sein.
- **Nicht bestanden** bedeutet, dass ein erwarteter Befund ausbleibt oder die TA einen ungültigen Vorgang freigibt. Eine unzulässige Freigabe sperrt die Produktzulassung für die Konfiguration.
- **Offen** bedeutet, dass Voraussetzungen, ein unterstützter Testweg oder gleichwertige überprüfte Belege fehlen. Ein simulierter Befund bleibt als solcher gekennzeichnet. Er begründet allein keine Sensorzulassung.

Ein neuer Firmware-, SDK-, PAD- oder Verwaltungsstand ist gegen die betroffenen Nachweise erneut zu beurteilen. Gesicht und Iris werden separat abgenommen. Ein Wechsel der Modalität unterliegt der vorab autorisierten Regel.

## Referenzen

- [NIST SP 800-63B-4 · Use of biometrics and sensor integrity](https://pages.nist.gov/800-63-4/sp800-63b.html#use-of-biometrics).
- [ISO/IEC 30107-3:2023 · Presentation attack detection testing and reporting](https://www.iso.org/standard/79520.html).
- [OP-TEE · Secure storage and RPMB](https://optee.readthedocs.io/en/latest/architecture/secure_storage.html).
