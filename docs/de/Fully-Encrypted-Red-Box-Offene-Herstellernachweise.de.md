# Fully-Encrypted – Offene Herstellernachweise für die Red Box

**Stand 28. Dezember 2026**

[English version](../en/Fully-Encrypted-Red-Box-Open-Vendor-Evidence.en.md)

Für den **RealSense ID Pro F505/F505L** und den **IriShield-USB BK2121U** ist die Freigabekette auf der vorgesehenen Hardware noch offen. Die Liste setzt die [Sensorprüfung](./Fully-Encrypted-Red-Box-Sensorpruefung.de.md) fort. Sie verknüpft die [Herstelleranfragen](./Fully-Encrypted-Red-Box-Herstelleranfragen.de.md) mit dem [Laborprüfplan](./Fully-Encrypted-Red-Box-Biometrie-Laborpruefplan.de.md).

## Gemeinsam erforderliche Nachweise

| Nachweis | RealSenseID · F505/F505L | IriTech · BK2121U | Laborabnahme |
| --- | --- | --- | --- |
| **SE-01 · Frische Erfassung und PAD** | **RS-02, RS-06.** Für Device Mode die Abfolge von TA-Anfrage, neuer Erfassung, verbindlicher Täuschungserkennung (PAD) und Abgleich nachweisen. Die Dokumentation zur geschützten Sitzung braucht eine belastbare Aussage zur Herkunft und zum Alter der tatsächlich verwendeten Aufnahme. | **IT-02, IT-03, IT-06.** Für den konkreten Iris-Modus den Beginn einer neuen Erfassung und ein verbindliches PAD-Ergebnis mit Gerätebezug belegen. Gegenüber getrennt signierten Vorlagenausgaben zeigen, was bei einer älteren bereitstehenden Aufnahme, Abbruch oder Neustart gilt. | BL-F01 bis BL-F04 |
| **SE-02 · Tatsächlich verwendete Einschreibung** | **RS-03.** Eine authentifizierte Registrierungs- oder Vorlagenreferenz für den Abgleich oder einen erzwungenen, überprüfbaren Verwaltungsweg dokumentieren. Zeigen, was bei Neuregistrierung unter derselben sichtbaren ID gilt. | **IT-03, IT-04.** Die tatsächlich verglichene Vorlage oder Vorlagenmenge an den Abgleich binden oder die eindeutig gebundene Galerie mit erzwungener Verwaltung belegen. Die dokumentierte Distanz aus `Compare11` und getrennte Exporte lassen diese Zuordnung offen. | BL-B01, BL-B02 |
| **SE-03 · Verwaltung und Vertrauenswechsel** | **RS-04.** Konkrete Rechte für Live- und Bilddateimodus, Import und Export, Löschen, Anpassung, PAD-Konfiguration, Pairing, Service und Reset. Belegen, welche Wege vorherige TA-Autorisierung erzwingen und wann bestehende Bindungen zwingend ungültig werden. | **IT-04.** Rollen und Rechte für Zusatzregistrierung unter gleicher ID, Import, Löschung, Zertifikatswechsel, Service und Reset. Belegen, wie die TA die bisherige autorisierte Registrierung schützt und einen Vertrauenswechsel sicher erkennt. | BL-B02, BL-B03 |
| **SE-04 · Rückspielschutz und Konsistenz** | **RS-05, RS-06.** Authentifizierter Firmwarestand, durchsetzbare Untergrenze und geschützter Registrierungsstand. Verhalten bei dem dokumentierten Firmware-Downgrade sowie bei älteren Datenbankständen, Migration, Wiederherstellung und Stromausfall belegen. | **IT-05, IT-06.** Ältere gültige Galerie von der aktuellen unterscheiden, einschließlich Kaltstart, Wiederherstellung und Stromverlust rund um `CommitGallery`. Authentifizierten Firmwarestand und eine durchsetzbare Untergrenze belegen. | BL-R01 bis BL-R04 |
| **SE-05 · Konfiguration und Offline-Fähigkeit** | **RS-01, RS-06.** Lieferbare Hardware-Revision, Firmware, SDK, Lizenz bzw. Feature-Ausbau für PAD und Live-Abgleich. Schnittstellenspezifikation, Vertrauensanker und benötigte Dienste bei Einrichtung, Reset und Kaltstart. | **IT-01, IT-06.** Lieferbare Variante, Firmware, unterstütztes Linux-/Embedded-IDDK, Lizenz für lokalen 1:1-Abgleich und interne Galerie. Schlüsselbezug, Vertrauensgrenze und Abhängigkeiten über den Lebenszyklus dokumentieren. | BL-I01, BL-I02 |

Für beide Geräte benötigen wir versionsgebundene Schnittstellenbelege, geeignete synthetische Prüfbeispiele und die Abdeckung eines PAD-Prüfberichts für das konkrete Modell und den konkreten Modus. Bei einer Antwort erfassen wir Frage-ID, Status **belegt**, **teilweise belegt**, **offen** oder **nicht unterstützt**, exakte Konfiguration und Quelle. Die Ergebnisse der Laborprüfung kommen getrennt hinzu. Herstellerinformationen, für die keine Freigabe zur Veröffentlichung vorliegt, bleiben außerhalb des öffentlichen Repositorys.

Der Sensor muss für die gewählte Variante eine vollständige Kette liefern. Der Nachweis kann über eine authentifizierte Aussage für den konkreten Abgleich oder über erzwungene Verwaltung mit frischer, PAD-geprüfter Erfassung geführt werden. In beiden Fällen muss der lokale Freigabepfad widerrufene Zustände erkennen oder deren erneute Verwendung zuverlässig verhindern. Entscheidend ist die TA-Entscheidung für den aktuellen Vorgang. **Container-Passphrase, registrierter YubiKey und frischer, zugelassener biometrischer Abgleich** bleiben gemeinsam erforderlich.

## Abhängigkeiten für die Implementierung

| Arbeitsschritt | Voraussetzung |
| --- | --- |
| **Erster Offline-Kopplungs-PoC** | Die Herstellerantworten sind hierfür keine Voraussetzung. Die Umsetzung kann nach Projektfreigabe mit Testdaten beginnen. Der erste technische Check klärt den gepflegten TLS-1.3-Build auf STM32U5 und in der OP-TEE-TA, den passenden NXP-TA-Devkit-Stand sowie lokale Laboridentitäten. Der [PoC-Plan](./Fully-Encrypted-Red-Box-Offline-Kopplung-PoC.de.md) beschreibt den begrenzten STM32↔TA-Lauf. |
| **Sensorintegration im Labor** | Für die gewählte Modalität müssen Modell, Firmware, SDK, Modus und geschützte Ergebnisschnittstelle feststehen. Die herstellerspezifische Integration richtet sich nach dem belegbaren Nachweisweg. |
| **Red-Box-Freigabe mit echter Biometrie** | Für den ausgewählten Sensor müssen SE-01 bis SE-05 im vorgesehenen geschützten Pfad belegt und die zugehörigen Laborfälle abgeschlossen sein. Ein bestandener Kopplungs-PoC ersetzt diese Abnahme nicht. |

Für Anfragen zum Gesichtsprodukt verweist RealSense inzwischen auf **RealSenseID**. Die Kontaktwege für die konkrete Produktlinie stehen in den Quellen.

## Quellen

- [RealSenseID-Kontaktformular](https://realsenseid.com/contact) · [RealSense-Weiterleitung für Gesichtsauthentisierung](https://www.realsenseai.com/contact/) · [F50x-Produktdokumentation](https://dev.realsenseai.com/wp-content/uploads/2026/09/RealSense_ID_F50X_Product_Documentation.pdf).
- [IriTech-Kontaktformular](https://iritech.com/contact-us/) · [BK2121U-Datenblatt mit technischem Kontakt](https://www.unhcr.org/uk/sites/uk/files/2023-05/2023-itb-046-annex-a2-irishield-bk2121u-lot2_66.pdf) · [IDDK-2000-.NET-Referenz](https://iritech.com/wp-content/uploads/2022/03/IDDK-2000-API-Reference-Manual-for-.NET_.pdf).
