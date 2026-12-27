# Fully-Encrypted – Herstelleranfragen zur Red-Box-Biometrie

**Stand 27. Dezember 2026 · Versandfertige Entwürfe**

[English version](../en/Fully-Encrypted-Red-Box-Vendor-Inquiries.en.md)

Die Anfragen sind für den technischen Support bzw. die Produktentwicklung bestimmt. Für das Gesichtsprodukt ist das [Kontaktformular von RealSenseID](https://realsenseid.com/contact) vorgesehen. IriTech bietet ein [Kontaktformular](https://iritech.com/contact-us/) an. Das für den BK2121U veröffentlichte [IriTech-Datenblatt](https://www.unhcr.org/uk/sites/uk/files/2023-05/2023-itb-046-annex-a2-irishield-bk2121u-lot2_66.pdf) nennt `collaboration@iritech.com` als technischen Kontakt. Nur freigegebene, nicht vertrauliche Aussagen und Quellen sollen ins öffentliche Repository gelangen.

## Anfrage an RealSense

**Betreff – RealSense ID Pro F505/F505L · Nachweis von Live-Abgleich und Einschreibungsstand im Offline-Betrieb**

Guten Tag liebes RealSense-Team,

für Fully-Encrypted prüfen wir den RealSense ID Pro F505 (Label F505L, F500-Modul) für eine offline betriebene Freigabekomponente. Eine Trusted Application (TA) in OP-TEE auf einem i.MX 8M Plus entscheidet über die Freigabe. Linux kann den Sensortransport vermitteln, liegt aber außerhalb unserer Vertrauensgrenze. Gesichtserkennung ist nur einer von drei Faktoren. Container-Passphrase und ein registrierter YubiKey sind ebenfalls erforderlich.

Uns interessiert der Device Mode mit lokalem Abgleich. Bitte leiten Sie die folgenden Fragen bei Bedarf an das Produkt- oder Firmware-Sicherheitsteam weiter.

1. **RS-01 · Modell und unterstützte Konfiguration.** Welche Hardware-Revision, Firmware, SDK-Version und Lizenz bzw. welches Feature-Paket unterstützen Offline-Live-Abgleich und verpflichtende Täuschungserkennung (PAD) im F505L? Welche Funktionen benötigen bei Einrichtung, nach einem Reset oder beim Kaltstart einen Dienst außerhalb des Geräts?
2. **RS-02 · Nachweis für eine neue Aufnahme.** Die SDK-Unterlagen beschreiben geschützte Sitzungen pro Anfrage. Wie erkennt die TA, dass ein positiver Befund aus einer erst nach ihrer konkreten Anfrage gestarteten Live-Erfassung stammt und PAD in genau diesem Lauf aktiv war und bestanden wurde? Kann die TA einen einmaligen Anforderungswert vorgeben oder die Zuordnung über eine dokumentierte geschützte Sitzung herstellen? Welches Verhalten ist bei Abbruch, Timeout, USB-Trennung und Neustart garantiert?
3. **RS-03 · Bindung an die tatsächlich verglichene Vorlage.** Der öffentliche Ergebnis-Callback liefert Status, Benutzer-ID und Score. Gibt es zusätzlich eine vom Sensor authentifizierte Kennung, Generation oder Zustandsreferenz für die Vorlage bzw. die Menge von Vorlagen, gegen die tatsächlich abgeglichen wurde? Falls die Bindung über eine unveränderliche Einschreibung statt über ein Ergebnisfeld erfolgt, wie wird eine Änderung unter derselben sichtbaren ID zuverlässig erkannt oder ausgeschlossen?
4. **RS-04 · Erzwungene Verwaltung.** Können Live-Abgleich und Verwaltung unterschiedlichen Berechtigungen unterliegen? Wie lassen sich Import und Export von Faceprints, bildbasierte Einschreibung und Authentisierung, Löschen, adaptive Änderungen, PAD-Konfiguration, erneutes Pairing, Service- und Reset-Pfade sperren oder ausschließlich einem vorher autorisierten Verwalter zuordnen? Bitte nennen Sie die für diese SKU aktiven Wege, eine mögliche Umsetzung mit der TA als geschützter Verwaltungsinstanz und die Vertrauensbindungen, die ein Reset entwertet.
5. **RS-05 · Datenbank- und Firmware-Rollback.** Die Produktdokumentation beschreibt Firmware-Rollback und Datenbankmigration. Wie kann die TA den tatsächlichen Firmwarestand und den Registrierungsstand offline authentisch überprüfen? Gibt es einen geschützten Mindeststand für Firmware bzw. eine rückrollgeschützte Kennung für Einschreibungen? Welcher Nachweis bleibt nach Neustart, Service, Migration oder unterstützter Wiederherstellung eines älteren Bestands bestehen?
6. **RS-06 · Prüfmaterial und Schutzgrenze.** Können Sie eine versionsgebundene Schnittstellenbeschreibung mit Ergebnisfeldern, Vertrauen in den Geräteschlüssel, Anforderungen an die Implementierung am geschützten Endpunkt und zulässigen Fehlerfällen bereitstellen? Hilfreich sind nachvollziehbare Testdaten ohne reale Gesichtsmerkmale und ein PAD-Prüfbericht oder eine Zusammenfassung mit genauer Modell-, Firmware- und Modusabdeckung. Falls die verfügbare SDK-Schnittstelle einen vertrauenswürdigen Host voraussetzt, bitten wir um eine explizite Angabe dieser Grenze.

Bitte kennzeichnen Sie je Frage, welche Eigenschaft ausgeliefert, optional, geplant oder nicht unterstützt ist. Geben Sie die betroffene Version, den Modus und die Quelle an. Wir können ein freigegebenes Herstellerverfahren für die Laborabnahme übernehmen.

Vielen Dank und freundliche Grüße  
Fully-Encrypted

## Anfrage an IriTech

**Betreff – IriShield-USB BK2121U · Frischer Irisabgleich, Vorlagenbindung und Schutz der Galerie**

Guten Tag liebes IriTech-Team,

für Fully-Encrypted prüfen wir den IriShield-USB BK2121U mit lokalem Irisabgleich und interner Galerie. Das Gerät soll offline arbeiten. Eine Trusted Application (TA) in OP-TEE auf i.MX 8M Plus soll das Ergebnis unabhängig von der Host-Anwendung prüfen können. Sie gibt einen Vorgang nur gemeinsam mit der Container-Passphrase und dem registrierten YubiKey frei.

Das öffentliche IDDK-2000-.NET-Handbuch beschreibt den Vergleich mittels `Compare11` und separat signierte, verschlüsselte Vorlagenausgaben. Bitte bestätigen Sie die folgenden Punkte für das tatsächlich lieferbare Gerät.

1. **IT-01 · Bestellvariante und Funktionsumfang.** Welche Modell- und Hardware-Revision, Firmware, IDDK-Version, Lizenz oder Option aktiviert lokalen 1:1-Abgleich, die interne Galerie und die geschützte Ergebnisübertragung? Sind diese Funktionen in einem aktuell unterstützten Linux- oder Embedded-SDK verfügbar und nach der Einrichtung vollständig offline nutzbar?
2. **IT-02 · Live-Erfassung und PAD.** Wie bindet der BK2121U einen Abgleich an eine neu gestartete Erfassung nach der Anfrage der TA? Wie unterscheidet der geschützte Prüfer eine neue Aufnahme von einem noch bereitstehenden Erfassungsergebnis nach Abbruch, Timeout oder Wiederanlauf? Welche Iris-PAD-Funktionen und authentisch prüfbaren Ausgaben sind für dieses Modell und diesen Modus vorgesehen? Gibt es einen modell- und versionsspezifischen Prüfbericht?
3. **IT-03 · Authentifizierter Match-Nachweis.** Liefert der Sensor eine signierte oder auf andere Weise authentifizierte Aussage, die einen frischen TA-Anforderungswert bzw. die geschützte Erfassungssitzung, die PAD-Entscheidung, das Resultat und die tatsächlich verglichene Galerie- oder Vorlagenreferenz zusammenführt? Wie unterscheidet sich dieser Nachweis von `GetEncryptedResultTemplate` und `GetEncryptedEnrolleeTemplate` mit Aufrufer-Zusatzdaten? Uns hilft eine genaue Angabe, welche Felder und Schritte durch den Geräteschlüssel bestätigt werden und ob dafür Vorlagen exportiert werden müssen.
4. **IT-04 · Änderung unter derselben Kennung.** Wenn ein Import einer vorhandenen Einschreibungs-ID weitere Vorlagen hinzufügt, was ändert sich an der nachprüfbaren Registrierungsreferenz? Falls die Bindung auf einer unveränderlichen Galerie beruht, welche Geräteprivilegien sperren Import, Zusatzregistrierung, Löschen, Zertifikatswechsel, Service und Werksreset? Lässt sich eine Änderung ausschließlich an vorherige Autorisierung durch die TA binden oder wird eine bisher gültige Vertrauensbindung bei Änderungen zwingend entwertet?
5. **IT-05 · Rollback und Stromausfall.** `LoadGallery` und `CommitGallery` beschreiben Laden und Persistieren. Welcher vom Sensor geschützte Zustand unterscheidet die aktuell autorisierte Galerie von einer älteren gültigen Galerie? Was beobachten TA und Gerät nach Stromverlust vor oder nach `CommitGallery`, unterstützter Wiederherstellung, Werksreset oder einem Firmwarewechsel? Gibt es eine authentifizierte Firmwareversion und eine durchsetzbare Untergrenze?
6. **IT-06 · Prüfbarkeit.** Können Sie die API- und Protokollbeschreibung für die vorgeschlagene BK2121U-Konfiguration, den sicheren Bezug des Geräteschlüssels, dokumentierte Verwaltungs- und Wiederherstellungsverfahren sowie ein freigegebenes Laborverfahren bereitstellen? Hilfreich sind Ergebnisbeispiele mit synthetischen Testdaten, die die Zuordnung zur Aufnahme und Vorlage zeigen. Bitte nennen Sie explizit gegebenenfalls vorausgesetztes Vertrauen in den Host oder dessen SDK.

Bitte kennzeichnen Sie je Frage, welche Eigenschaft ausgeliefert, optional, geplant oder nicht unterstützt ist. Geben Sie Version, Modus und Quelle an. Die Schnittstellenspezifikation und ein freigegebenes Laborverfahren sind für uns die Grundlage der nächsten Bewertung.

Vielen Dank und freundliche Grüße  
Fully-Encrypted

## Antwortprüfung im Projekt

Für jede Frage dokumentieren wir Status, genaue Konfiguration, Beleg, Prüffall und offene Einschränkung. Eine Produktbeschreibung, eine Benutzer-ID, getrennt signierte Exporte oder eine allgemeine PAD-Bescheinigung genügen für die vollständige Freigabekette nicht. Wenn der Hersteller keine authentifizierte Aussage zum konkreten Abgleich anbietet, prüfen wir den vom Hersteller belegten, erzwungenen Verwaltungsweg aus der [Sensorprüfung](./Fully-Encrypted-Red-Box-Sensorpruefung.de.md). Der [Laborprüfplan](./Fully-Encrypted-Red-Box-Biometrie-Laborpruefplan.de.md) verknüpft die Antworten mit der TA-Entscheidung. Die [Liste der offenen Herstellernachweise](./Fully-Encrypted-Red-Box-Offene-Herstellernachweise.de.md) ordnet beide Anfragen den Abnahmekriterien zu.

## Referenzen

- [RealSenseID-Kontaktformular](https://realsenseid.com/contact) · [F50x Product Documentation](https://dev.realsenseai.com/wp-content/uploads/2026/09/RealSense_ID_F50X_Product_Documentation.pdf), §§ 5, 6 und 7 · [RealSenseID SDK](https://github.com/realsenseai/RealSenseID/tree/a646592530db31d329334858ef5a022f99e9f2c9).
- [IriTech BK2121U – Datenblatt mit Kontaktangaben](https://www.unhcr.org/uk/sites/uk/files/2023-05/2023-itb-046-annex-a2-irishield-bk2121u-lot2_66.pdf) · [IDDK 2000 .NET API Reference Manual, v1.4](https://iritech.com/wp-content/uploads/2022/03/IDDK-2000-API-Reference-Manual-for-.NET_.pdf), §§ 3.4–3.6 und 3.8 · [MOSIP Marketplace BK2121U](https://marketplace.mosip.io/products/200).
