# Fully-Encrypted – Red Box: H0-Laborbereitschaft

**28. Dezember 2026 · H0-Dokumentationsbefund · H1 nicht zur Ausführung bereit**

[English](../en/Fully-Encrypted-Red-Box-H0-Lab-Readiness.en.md)

## 1. Bewertungsstand und Grenze

Geprüfter Projektstand: [main, `daed368c4307d4fba91c117d47be9c8e5adadfd2`](https://github.com/Robin-Goerlach/Fully-Encrypted/commit/daed368c4307d4fba91c117d47be9c8e5adadfd2). Die deutschen und englischen Entwurfsdokumente wurden abgeglichen; im geprüften Baum liegen keine gerätespezifischen Arbeitsanweisungen (AGENTS.md), Firmware-/TA-Quellen, Build-Artefakte oder ausgefüllten Laborprotokolle vor. Dieses Dokument ergänzt die bestehenden Pläne um eine Bereitschaftsbewertung, keine neuen Produktanforderungen.

**H0 ist dokumentarisch bearbeitet; die Laborbereitschaft ist nicht nachgewiesen.** Keine physische Bestandsprüfung, Kompilierung, Flash-Aktion, Provisionierung, Bestellung, Anfrage an Hersteller oder Geräteprüfung wurde ausgeführt. „Offen“ bezeichnet fehlende Nachweise, nicht die nachgewiesene Abwesenheit eines Geräts. Quellbefund, Herstellerangabe, funktionaler Laborbefund und Produktfreigabe bleiben getrennt.

### Feststehender Entwurf

- [Schutzstufen](./Fully-Encrypted-Schutzstufen.de.md), [Bedrohungsmodell](./Fully-Encrypted-Bedrohungsmodell.de.md), [Architektur](./Fully-Encrypted-Architektur.de.md) und [Vertrauenspfade](./Fully-Encrypted-Red-Box-Vertrauenspfade.de.md): Die TA entscheidet über alle drei Pflichtfaktoren für dieselbe Box, Generation, Freigaberegel, denselben Zweck und Vorgang bzw. dieselbe Sitzung. Der unverpackte Datenschlüssel verbleibt im geschützten Bereich. Linux und normale Aufrufer erhalten keine allgemeine Entpackfunktion. Ein autorisierter Klartext-Endpunkt hat eigene Vertrauensanforderungen; ein kopierter Container allein überträgt kein Vertrauen. Historische Kopien behalten die Bedingungen ihres früheren Stands; Widerruf auf dem aktiven Freigabesystem ist nicht globaler Widerruf historischer Kopien.
- [Plattformen](./Fully-Encrypted-Red-Box-Plattformen.de.md), [Bedieneinheiten](./Fully-Encrypted-Red-Box-Bedieneinheiten.de.md), [STM32-Laboraufbau](./Fully-Encrypted-Red-Box-STM32-Laboraufbau.de.md): STM32U5G9J-DK2 als erstes Terminal für das Labor und 8MPLUSLPD4-EVK mit OP-TEE sind Referenzkandidaten, keine qualifizierte Produktplattform. Das Terminal ist kein vierter Nutzerfaktor.
- [Minimaler Kopplungs-PoC](./Fully-Encrypted-Red-Box-Offline-Kopplung-PoC.de.md): direkte Verbindung J7 → CN2, STM32 als TLS-1.3-Client, PoC-TA als Server, Linux ausschließlich Bytetransport. USB CDC ACM bleibt ein Kandidat. Eine bekannte Paaridentität je Endpunkt, ein vollständiger Handshake und eine synthetische Operation pro Positivlauf; getrennte Negativläufe. Keine Sensoren, YubiKeys, realen Passphrasen, Container oder Datenschlüssel.

### Erneut nachvollzogener Quellbefund

Der [Befund OP-TEE/TLS](./Fully-Encrypted-Red-Box-OP-TEE-TLS-und-Biometrieschutz.de.md) wird durch erneute Einsicht in die genannten Quellen gestützt:

- [Manifest](https://github.com/nxp-imx/imx-manifest/blob/imx-linux-wrynose/imx-6.18.54-2.2.0.xml): BSP 6.18.54_2.2.0; [Rezept 4.11.0.imx](https://github.com/nxp-imx/meta-imx/blob/ffccad6c7c7c430879db4db47f96c81c2d5bc43e/meta-imx-bsp/dynamic-layers/meta-arm/recipes-security/optee/optee-os_4.11.0.imx.bb) nennt `SRCREV=7fdd331b8c956d198d4c9140436ff29d38e65f1f`.
- [Versionsheader](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/mbedtls/include/mbedtls/build_info.h) nennt Mbed TLS 3.6.6; [Konfigurationswahl](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/mbedtls/include/mbedtls/mbedtls_config.h) verweist für Benutzer-TAs auf [mbedtls_config_uta.h](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/include/mbedtls_config_uta.h). Dort fehlen die TLS-Schalter MBEDTLS_SSL_TLS_C, MBEDTLS_SSL_SRV_C und MBEDTLS_SSL_PROTO_TLS1_3.
- [NXP-Quellliste](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/lib/libmbedtls/sub.mk): ssl_msg.c und ssl_tls13_keys.c liegen im Baum, fehlen aber in der Liste gegenüber dem [Upstream-Build 3.6.6](https://github.com/Mbed-TLS/mbedtls/blob/mbedtls-3.6.6/library/CMakeLists.txt). [TA-Devkit-Makefile](https://github.com/nxp-imx/imx-optee-os/blob/7fdd331b8c956d198d4c9140436ff29d38e65f1f/ta/mk/ta_dev_kit.mk): libmbedtls.a wird abhängig von CFG_TA_MBEDTLS eingebunden.

**Konsequenz:** Für die unveränderte Referenzkonfiguration ist ein direkt nutzbarer TLS-1.3-Server in der Benutzer-TA nicht belegt; die dokumentierten fehlenden Schalter und Quelldateien schließen die Annahme aus, die Standardbibliothek sei bereits vollständig dafür konfiguriert. Ein gezielter vollständiger TLS-Port bleibt ein zu prüfender Weg. 3.6.8 ist nur ein Vergleichsstand; Wartungsstatus und Sicherheitsmeldungen des tatsächlich gewählten Patchstands wurden in H0 nicht neu bewertet. Weder der aufgelöste lokale BSP-Build noch ein Devkit, Linkergebnis oder Handshake wurde geprüft.

### Konsistenz und notwendige Klarstellung

Keine materielle Abweichung vom Initialisierungsauftrag festgestellt. Drei mögliche Fehlinterpretationen werden hier ausdrücklich ausgeschlossen: (1) Die noch offene endgültige Terminalwahl widerspricht nicht der STM32-Laborpriorität. (2) Die Nutzung von J7 für Sensor-Einzeltests im [allgemeinen Laborplan](./Fully-Encrypted-Red-Box-Testaufbau.de.md) ist eine andere Topologie als J7 → CN2 im H1; nicht gleichzeitig voraussetzen. (3) Der funktionale PoC erlaubt deklarierte synthetische Identitäten und Laborzeit, qualifiziert aber weder die Gerätebindung der Schlüssel an zugelassene Firmware noch geschützte Eingabe oder vertrauenswürdige Produktzeit. Keine Änderung der bisherigen Anforderungen nötig.

## 2. H0-Bereitschaftsmatrix

| Baustein | Soll | Belegter Iststand | Fehlender Nachweis / Status | Phase |
| --- | --- | --- | --- | --- |
| STM32U5G9J-DK2 | Konkretes Laborboard, passende Revision und Dokumentation UM3223 | Modell und Herstellerreferenz dokumentiert | **Verfügbarkeit offen**; Aufdruck, Revision, Zustand und Lieferumfang | H0/H1 |
| 8MPLUSLPD4-EVK | Konkretes EVK, unterstützter Bootdatenträger, passende Versorgung | Referenzmodell und NXP Quick Start Guide dokumentiert | **Verfügbarkeit offen**; Boardrevision, Netzteil, Bootmedium, eMMC | H0/H1 |
| Direkte USB-Verbindung | Passendes USB-A→USB-C-Datenkabel J7→CN2, unterstützte Versorgung, sichere USB-Rollen | Anschlussplan und Strompfad dokumentiert; STM32 JP1 5–6 nur bei passender Revision und USB-Versorgung gemäß UM3223 | **Kabelverfügbarkeit offen**; tatsächliche Anschlüsse und Leistungsbudget prüfen; stabile Verbindung im späteren Lauf | H0/H1 |
| STM32-Build | Passender festgelegter STM32CubeU5-Stand, Toolchain, TLS-Client/CDC ACM | STM32CubeU5 und CDC ACM Kandidat | **Build-Umgebung offen**; Versionsstand, Konfiguration, reproduzierbarer Build | H0/H1 |
| NXP-Build/OP-TEE | BSP, Image, Bootloader/OP-TEE/Client, passendes TA-Devkit und Cross-Toolchain aus demselben Build | Referenz und Quellrevision bekannt | **Build-Umgebung und TA-Devkit-Verfügbarkeit offen**; Manifest, Layer/Patches, Export, ABI, Artefakthashes sowie Baseline-/Laufnachweis | H0/H1 |
| TLS und Plattformdienste | Vollständiger gepflegter TLS/X.509/PSA-Build auf beiden Endpunkten; TA-Server, Entropie, Schlüsselzugriff, lokale Gültigkeitsprüfung | Negativer Standardkonfigurationsbefund; Architektur TL-01–TL-05 dokumentiert | Offen; vollständige Quellen-/Konfigurationsprüfung einschließlich Symbolbesitz, Wartung/Sicherheitsmeldungen, Laufzeitressourcen und Linknachweis | H1 |
| Laboridentitäten/Transport | Lokale Labor-CA, genau ein registriertes Paar, fremde Testidentitäten, Linux-Relay nur für TLS | Profil PO-04/06/07 und PC-01–05 geplant | Offen; Laborstation, Rollen/öffentliche Fingerprints, gültige und abgelaufene Zertifikate, kontrollierte Zeit, Relay-Artefakt und Statusgrenze | H1 |
| Geschützte Eingabe/Anzeige | Qualifizierte Bootkette, isolierter Touch-/Displaypfad, Puffer und Debugzustand | Konzept und ST-A02/03/04/05, KP-01–05 | Offen; keine reale Passphrase in H1 | H2 |
| Externer Authentikator/Biometrie | YubiKey 5C NFC, PIV (Referenz Slot 9C, PIN/Touch Always soweit unterstützt); frischer zulässiger Sensorpfad | Kandidaten und Prüfpläne; RealSense F505/F505L und IriShield BK2121U nicht qualifiziert | Offen; Bestände, Schlüsselherkunft/Bestätigung, SE-01–05 und BL-F/B/R/I | H3/H4 |
| Persistenz/Ersatz | TA- und Sensorzustand gesondert gegen Rollback; geprüfter gleichwertiger Ersatz | eMMC-RPMB Kandidat, kein Nachweis aktiver qualifizierter Speicherung | Offen; BEIDE Zustandsgrenzen, Übernahme/Widerruf, Stromverlust, Backup/Migration und historische Kopien | H4 |

## 3. Entscheidungsschranke für H1

**Vor H1-Vorbereitung:** Bestandsliste mit beiden Boards, Revisionen, Netzteil, Bootmedium, Kabel und vorhandenem Build-Rechner/Toolchain/Devkit samt Verfügbarkeit; fehlende Gegenstände kennzeichnen. Keine Bestellung. Die spätere Vorbereitung, inklusive Software-/Firmwarearbeit, bedarf eines eigenen Auftrags.

**Vor dem eigentlichen H1-Handshake-Lauf (Startkriterien, PO-01–07, TL-01–05):**

1. Referenzaufbau und Versorgung gemäß konkreten Boardrevisionen verifiziert. Wiederherstellbarer Labor-Bootstand; dokumentierte USB-Rollen und funktionaler OP-TEE/USB-Baseline-Test. Keine produktiven Geräte.
2. Versionen und Prüfsummen von BSP/Layern/Patches, Bootartefakten, TA-Devkit/ABI, Toolchains, STM32CubeU5, Firmware, TA und Relay festgeschrieben. Bibliotheksversionen für beide Rollen anhand Wartung und Sicherheitsmeldungen ausgewählt; vollständiger TLS-/X.509-/PSA-Build und eindeutige Symbolzuordnung per Linkmap nachgewiesen. Keine unkoordinierten Doppelimplementierungen.
3. Geeignete Zufallsquelle und Schlüsselzugriff je Endpunkt sowie lokal prüfbare Zertifikatsgültigkeit beschrieben und für den Laboraufbau betriebsfähig. Plausible kontrollierte Laborzeit darf nur als solche gelten; Prüfung nicht abschalten. Getrennte, synthetische Laboridentitäten und negative Zertifikatsfälle vorbereitet, erwartete Peer-Schlüssel und Rollen auf beiden Seiten vorab verifiziert. Keine Geheimnisse im Bericht.
4. Vollständiges TLS-1.3-Profil, Zertifikatsprüfung und Peer-Bindung beidseitig aktiviert; kein 0-RTT, keine Wiederaufnahme, kein Versionsfallback. Nachvollziehbare Build-Grenze zwischen STM32, TA und normalem Relay, begrenzte Puffer und Abbruchlogik. Laufzustand, Debuggrenzen und synthetischer Testwert festgelegt. Netzwerk beim Test getrennt.

**Erst im H1-Lauf zu belegen:** PC-01 bis PC-05, einschließlich tatsächlicher TLS-Platzierung durch Build- UND Laufnachweis, beidseitig erfolgreich geprüfter Identitäten, Offline-Kaltstart, genau einmal erfolgreicher synthetischer Operation, getrennten Ablehnungen fremder Peers (auch gleiche Labor-CA), abgelaufener Zertifikate und alter Vorgänge, Abbruch/Neustart sowie begrenzter Ressourcen. Wiederholung nach Abbruch muss frisch starten. Erfolgreicher Build allein ist kein Handshake-Nachweis. Ein vereinbartes, vorab protokolliertes Laborbudget für Heap, Stack, Puffer, Laufzeit und Wiederholungen ersetzt keine Messung.

**Abbruch/Stop:** Nicht verifizierbare Versorgung, unpassendes Devkit oder ABI, unvollständiger Build, unklarer Schlüsselzugriff bzw. Entropie oder keine plausible lokale Zeitbasis: nicht in den Handshake-Lauf wechseln. Bei falschem Endpunkt, offengelegten Kanalgeheimnissen, fehlender Peer-Prüfung, unzulässigem TLS-Modus, fälschlich akzeptiertem Negativfall, unkontrolliertem Ressourcenverbrauch oder inkonsistentem Zustand den Lauf abbrechen und Befund sichern. Abbrüche als bewusst geplante Negativfälle sind dagegen nur dann bestanden, wenn sie wie PC-04 sicher verworfen werden. USB- oder Linux-TLS-Funktionstest ggf. separat kennzeichnen; niemals als STM32↔TA-Kopplung bestehen lassen.

### Erwartete Nachweisartefakte des späteren Laufs

- Revisions- und Topologieprotokoll, Strom-/USB-/Boot-/Debugzustand, Offline-Nachweis, Artefakt-Manifest mit öffentlichen Hashes und reproduzierbaren Buildangaben.
- Aufgelöster NXP-Rezeptstand, TA-Devkit/ABI, Build-Konfigurationen, Linkmaps/Symbolinventar, nachvollziehbare Zuordnung der laufenden Firmware/TA und minimale dokumentierte Shared-Memory-/Relay-Schnittstelle; zulässige redigierte Transportbeobachtung. Chiffrat allein genügt nicht.
- Öffentliche Laboridentitäts-Fingerprints, Rollen, Gültigkeits-/Zeitbasis und erlaubte Statusausgaben; keine privaten Schlüssel, echten Passphrasen, Session-Secrets, biometrischen Daten oder wiederverwendbaren Freigaben.
- Laufprotokoll zu PC-01–05: Datum, Test-ID, Soll/Ist, Ergebnis (bestanden/fehlgeschlagen/blockiert/nicht ausgeführt), Beleg, Handshake- und Ressourcenmessungen, Wiederholung und Abbruchgrund. Verweis auf KP/ST-A-Anforderungen; Produktprüfungen separat offen halten.

## 4. Abhängigkeiten erst für H2–H4

H2: ST-A02–05 (geschützte Anzeige, Eingabe, Puffer, Boot-/Debugzustand); H3: Token mit aktiver Bestätigung und Sensorpfad, [Sensorprüfung](./Fully-Encrypted-Red-Box-Sensorpruefung.de.md), [Herstelleranfragen](./Fully-Encrypted-Red-Box-Herstelleranfragen.de.md), [offene Herstellernachweise](./Fully-Encrypted-Red-Box-Offene-Herstellernachweise.de.md) SE-01–05, RS-01–06/IT-01–06. RealSense: geschützte Sitzungen und Downgrade dokumentiert, tatsächliche Vorlagenbindung/Rückspielschutz offen. IriShield: lokale Galerie, Vergleichsdistanz und separat signierte Exporte dokumentiert, Verknüpfung frischer PAD-geprüfter Aufnahme mit tatsächlich verglichener Vorlage offen. Nur Nachweisweg A (authentifizierte konkrete Aussage) oder B (erzwungene Verwaltung plus frische PAD-geprüfte Erfassung) ist zulässig.

H4: [OP-TEE-/Biometrieschutz](./Fully-Encrypted-Red-Box-OP-TEE-TLS-und-Biometrieschutz.de.md) BR-01–06 und [13 Biometrie-Laborfälle](./Fully-Encrypted-Red-Box-Biometrie-Laborpruefplan.de.md), insbesondere BL-R01–04 und BL-I01–02, VA-01–07. RPMB ist für den TA-Zustand eigenständig zu qualifizieren; keine automatische Absicherung einer Sensorgalerie. Die Herstellerantworten zu Frische, PAD, verwendeter Vorlage, Verwaltung, Rückspielschutz und Offline-Lizenz blockieren H3/H4, **nicht H1**. Keine erneute Sensorrecherche, keine Herstellerantwort als eingegangen unterstellt. Arduino bleibt optional außerhalb des Vertrauenspfads.

An den Software-Arbeitsstrang ergibt sich aus H0 keine neue Implementierungsvorgabe: nur die bereits definierten fachlichen Operations-/Containerbindungen, Fehlerzustände und Schlüsselhoheit bleiben Schnittstellenbedingungen für spätere Integration. Der passphrasengeschützte Software-Container ist unabhängig.

## 5. H0-Schlussentscheidung

**H1 ist planbar, aber weder vorbereitet noch zur Ausführung freigegeben.** Unbestätigter Laborbestand und fehlende Build-/Devkit-Nachweise sind offene Bereitschaftsvoraussetzungen. Der konkret belegte technische Engpass ist der nicht direkt verfügbare vollständige TLS-1.3-Server im Referenz-TA-Standardbuild; sein gezielter Port ist noch nicht praktisch nachgewiesen. Alle PC-Tests sind nicht ausgeführt.

**Kleinste nächste Aktion (separater Auftrag):** einen reinen Bestands- und Versionsabgleich des Minimalaufbaus durchführen: beide Boards samt Revision, Netzteil/Bootmedium, geeignetes Datenkabel und vorhandenen Build-Rechner/Toolchains/TA-Devkit mit Status vorhanden/nicht vorhanden/unbestätigt erfassen. Erwarteter Nachweis: ausgefüllte, nicht geheime H0-Matrix mit zulässigen Herstellerreferenzen und Bestandsbelegen; danach entscheiden, ob Vorbereitung der TL-01–05 beginnen kann. Keine Beschaffung oder Build-Arbeit in diesem Block.
