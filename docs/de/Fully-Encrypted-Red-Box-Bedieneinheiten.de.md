# Fully-Encrypted – Bedieneinheiten für die Red Box

**Stand 27. Dezember 2026 · Unterlagenprüfung und Oberflächenentwurf**

[English version](../en/Fully-Encrypted-Red-Box-Terminals.en.md)

## 1. Ergebnis

**Das STM32U5G9J-DK2 ist der erste Kandidat für einen Laboraufbau.** Die Platine bringt einen kapazitiven 5-Zoll-Touchscreen mit 800 × 480 Pixeln mit, sodass sich längere Passphrasen ohne zusätzliches Display untersuchen lassen. Das **NXP MIMXRT700-EVK mit RK055MHD091A0-CTG** ist der zweite Kandidat. NXP dokumentiert für den RT700 einen hardwaregestützten Vertrauensanker und DICE-basierte Geräteattestierung. Ob diese Belege im konkreten Aufbau an die zugelassene Bedienfirmware und ihren Kanalschlüssel gebunden werden können, ist ein zentraler Prüfpunkt. (ST-1, ST-2, NX-1)

Für keines der untersuchten Geräte ist eine **vollständige, einsatzbereite Verbindung für die Red Box bis in OP-TEE** dokumentiert. Die beiden Entwicklungsboards können als Grundlage für eine eigens qualifizierte Bedieneinheit dienen. Kommerzielle Geräte zeigen Teile des gewünschten Konzepts. Ihre dokumentierten Schnittstellen belegen den vollständigen Fully-Encrypted-Pfad nicht.

Die Bedieneinheit übernimmt **geschützte Anzeige, Eingabe und lokale Bestätigung** der Container-Passphrase. Die drei Pflichtprüfungen bleiben bei der OP-TEE-Trusted-Application (TA) auf dem i.MX 8M Plus. Der **separate YubiKey** bleibt Besitzfaktor und die **frische Iris- oder Gesichtsprüfung** der biometrische Faktor. Eine gepaarte Bedieneinheit ist Teil des Eingabepfads. Ihr Geräteschlüssel ersetzt keinen dieser Faktoren. Maßgeblich sind [Vertrauenspfade bis in OP-TEE](./Fully-Encrypted-Red-Box-Vertrauenspfade.de.md), insbesondere TP-01 bis TP-04, sowie der [Laborplan](./Fully-Encrypted-Red-Box-Testaufbau.de.md).

## 2. Konkrete Kandidaten

| ID und Modell | Was die Unterlagen belegen | Einschätzung für die Red Box |
| --- | --- | --- |
| **BE-01 · ST STM32U5G9J-DK2** | Cortex-M33 mit TrustZone, integriertes kapazitives 5-Zoll-Display, USB-Geräteschnittstelle und eigener Entwicklungs-/Debugpfad. STM32CubeU5 beschreibt Sicherheitsbausteine für Start, Aktualisierung und Isolation. (ST-1, ST-2) | **Erster Integrationskandidat.** Vor einer Freigabe müssen die Kontrolle von Touch, Anzeige, Bildspeicher und einem Vertrauensindikator, die Überprüfbarkeit des Firmwarestands und ein gerätegebundener, nicht exportierbarer Kanalschlüssel praktisch belegt sein. Ein Board mit Standarddemo und offenem Debugzugang bleibt ein Laborgerät für synthetische Eingaben. |
| **BE-02 · NXP MIMXRT700-EVK + RK055MHD091A0-CTG** | MCUXpresso dokumentiert das Display als unterstütztes 5,5-Zoll-MIPI-Panel für das EVK sowie USB-Konfigurationen. Für den RT700 dokumentiert NXP EdgeLock Secure Enclave, Secure Boot, geschützten Debug und Geräteattestierung mit DICE. (NX-1) | **Zweiter Integrationskandidat.** Sinnvoll für die Untersuchung der Geräteidentität und Firmwarebindung. Nachzuweisen sind das genaue Attestierungsprofil, der im Offline-Betrieb lokal überprüfbare Nachweis für Firmware und Kanalschlüssel sowie die geschützte Ein-/Ausgabe auf dem konkreten Board. |
| **BE-03 · Ledger Flex** | Der Hersteller beschreibt einen vom Secure Element gesteuerten Touchscreen und USB-C. Der Entwicklerbereich veröffentlicht ein App-Modell und einen Reviewprozess für Geräteanwendungen. (LX-1) | **Referenz für eine geschützte Anzeige.** Für Fully-Encrypted fehlt ein belegter App- und Zulassungsweg für frei gewählte Container-Passphrasen, gepaarte Gegenstellenidentität und einen vom Gerät bis zur OP-TEE-TA geschützten Kanal. Ein Secure Element allein qualifiziert diesen Weg nicht. |
| **BE-04 · Trezor Safe 5** | Herstellerunterlagen beschreiben die Eingabe einer Wallet-Passphrase am Gerät für einen Wallet-Vorgang. (TR-1) | **Referenz für die Bedienung.** Die dokumentierte Wallet-Passphrase gehört zu einem anderen Produktablauf. Für eine Fully-Encrypted-Passphrase und eine authentisierte, vorgangsgebundene Übergabe an unsere TA ist kein freigegebener allgemeiner Modus belegt. |
| **BE-05 · REINER SCT cyberJack RFID komfort USB-C** | Der Hersteller dokumentiert geschützte PIN-Eingabe für Chipkarten sowie Displayanzeigen, etwa zum Berechtigten bei der eID-Funktion. (RE-1) | **Referenz für getrennte Anzeige und Bestätigung.** Der dokumentierte Eingabepfad gilt dem Karten-PIN- bzw. eID-Vorgang. Frei wählbare Container-Passphrasen samt Box-Anzeige und lokal gepaartem OP-TEE-Endpunkt sind nicht belegt. |

Eine Tastatur am gewöhnlichen Linux-Host und dessen HDMI-Oberfläche bleiben Hilfsmittel für Vorversuche. Eine native TUI auf dem i.MX 8M Plus ist ein eigener Architekturpfad. Sie käme infrage, wenn der konkrete Plattformstand Eingabe, Anzeige, relevante Controller und Bildspeicher exklusiv unter die erforderliche geschützte Kontrolle stellen kann. Die Dokumentation zu einer TUI und das Vorhandensein von TrustZone auf dem Prozessor belegen diese konkrete Konfiguration nicht. (GP-1, OP-1)

## 3. Vertrauenswürdige Anbindung an OP-TEE

| ID | Was die Bedieneinheit nachweisen muss |
| --- | --- |
| **BT-01 · Lokale Bediengrenze** | Touch und Darstellung werden durch den zugelassenen Gerätestand verarbeitet. Der Host bekommt weder Tastaturereignisse im Klartext noch eine exportierbare Passphrase. Anzeige, Bildspeicher, relevante Busse und DMA, Diagnosepfade und Firmwareupdate gehören zur Prüfung. Ein spezieller, durch die Bedieneinheit kontrollierter Status zeigt die echte geschützte Eingabe. Ein normales USB-Aktivitätslicht kann diese Rolle nicht übernehmen. |
| **BT-02 · Beidseitige Gerätebindung** | Die Bedieneinheit erkennt die registrierte Red-Box-Freigabekomponente. Die TA erkennt die registrierte Bedieneinheit einschließlich des für den Kanal vorgesehenen Schlüssels und überprüft den zugelassenen Gerätestand. Eine USB-Kennung, eine Seriennummer aus Linux oder der Besitz eines ungeprüften Zertifikats genügen nicht. Registrierung und Ersatz erfolgen über den geschützten Verwaltungsvorgang. |
| **BT-03 · Geschützter Kanal** | Referenz für den Laboraufbau ist eine kabelgebundene lokale Verbindung, zunächst ein dokumentierter USB-Datenpfad mit zuverlässigem Transport. Eine standardisierte beidseitig authentisierte Verbindung, beispielsweise TLS 1.3, wird erst dann akzeptiert, wenn ihre Endpunkte in der Bedieneinheit und der TA oder einer ausdrücklich abgenommenen geschützten Komponente liegen. Linux darf nur geschützte Daten weiterleiten. Freigabedaten werden erst nach beidseitiger Authentisierung übertragen, ohne Early Data. (OP-1, TLS-1) |
| **BT-04 · Vertrauenswürdiger Vorgang** | Die TA liefert den authentisierten Box-Bezug, den Zweck und die Angaben zum laufenden Vorgang. Die Anzeige zeigt diese Daten aus dem geschützten Pfad. Bei gleichnamigen Boxen muss die Anzeige eine bei der Einrichtung bestätigte unterscheidbare Referenz darstellen. Die Eingabe wird nur für diesen Vorgang übertragen und angenommen. Abbruch, Fristablauf, Wegfall der Verbindung und Neustart machen eine erneute Bestätigung erforderlich. |
| **BT-05 · Offline und Lebenszyklus** | Eine eingerichtete Kombination muss ohne Netzwerk entsperren können. Boot- und Firmwarevertrauen, beidseitige Identitäten und Zulassungsdaten müssen hierfür lokal überprüfbar sein. Bei Austausch und Updates wird unter der bisherigen vollständigen Freigaberegel neu qualifiziert. Entwicklungsmodus, Debugpfade und aufgehobene Paarung müssen zur Sperre des freizugebenden Profils führen. |

Beim **ersten Aufbau** steht der STM32 als getrennte Einheit neben dem vorhandenen i.MX-8M-Plus-EVK. Der YubiKey und der Sensor behalten ihre eigenen Pfade. Falls der Laboraufbau einen USB-Datenhub benötigt, werden direkter Anschluss und Hub als getrennte Topologien protokolliert. Die Richtung der USB-Rollen und der Nutzer-Datenanschluss werden vorab anhand der Platinenrevision geprüft. Firmware- und Geräteidentitätsnachweise, geschützte Displaysteuerung und der TA-Endpunkt sind Entscheidungsmerkmale. Wenn der ST-Aufbau hier keinen belastbaren Weg bietet, wird der RT700 anhand derselben Kriterien beurteilt.

## 4. Konzeptansicht der Oberfläche

![Konzeptansicht einer separaten Red-Box-Bedieneinheit mit geschützter Anzeige, maskierter Passphrase und Bildschirmtastatur](../assets/red-box-passphrase-concept.png)

**Konzeptgrafik des Passphrasenschritts.** „Projektarchiv“ ist ein Beispielname. Die Proportionen, die Tastenbelegung und die dargestellte Anzeige sind kein gemessenes Layout für eines der Boards. Die Leuchte steht für einen von der geschützten Bedieneinheit kontrollierten Indikator. Sie wird durch die Zustandsanzeige „Geschützte Eingabe“ ergänzt, sodass Farbe allein keine Sicherheitsinformation tragen muss. Die sechs Punkte sind Platzhalter für eine maskierte Eingabe.

| Vorschlag Deutsch | English copy | Funktion |
| --- | --- | --- |
| Geschützte Eingabe | Protected entry | Anzeige ausschließlich nach erfolgreicher Prüfung des geschützten Eingabepfads. |
| Projektarchiv öffnen | Open Project Archive | Beispieleintrag. Der tatsächliche Text zeigt den bestätigten Box-Namen und bei Bedarf die zugehörige Referenz. |
| Container-Passphrase | Container passphrase | Maskiertes lokales Eingabefeld. |
| Weiter | Continue | Übergibt die Eingabe für den aktuellen Vorgang. Die Prüfung per YubiKey und frischer Biometrie bleibt erforderlich. |
| Abbrechen | Cancel | Verwirft Eingabe und laufenden Vorgang. |

Für die spätere Tastaturqualifikation sind längere Eingaben, Leerzeichen, Groß-/Kleinschreibung, Löschen, die unterstützten Sonderzeichen und sichtbare Layoutwechsel zu testen. Das genaue Zeichenprofil ist vor Umsetzung gemeinsam für Registrierung und Entsperrung festzulegen. Stille Kürzung, Entfernen von Leerzeichen und unerwartete Änderungen der Zeichenfolge sind zu vermeiden. Im Konzept gibt es keinen Import aus der Zwischenablage des Hosts.

## 5. Prüfpunkte für den nächsten Laborlauf

| ID | Vorgesehener Nachweis |
| --- | --- |
| **BT-A** | Auf der echten Displaygröße einen vollständigen Ablauf mit synthetischen Passphrasen bewerten. Gewählte Box, Vorgang, Eingabestatus und lokale Abbruchmöglichkeit bleiben erkennbar. Dazu längere Eingaben und Zeichen aus den vorgesehenen deutschen und englischen Tastaturebenen prüfen. |
| **BT-B** | Anhand von Boardrevision und Firmware den Schutz von Touchpfad, Bildspeicher, Statusindikator und Geräteschlüssel dokumentieren. Eine Testkonfiguration ohne diesen Nachweis zählt als Bedienversuch. |
| **BT-C** | Beide Endpunktidentitäten prüfen. Ein nicht registriertes Gerät oder ein nicht zugelassener Firmwarestand führt zur Sperre. Diagnose der ungeschützten Seite zeigt keine Klartexteingaben und keine wiederverwendbaren Freigabewerte. |
| **BT-D** | Offline nach Kaltstart eine synthetische Eingabe für die vorgesehene Box ausführen. Andere Box, unpassender Zweck, Abbruch, Timeout oder Verbindungsverlust werden kontrolliert abgewiesen. |
| **BT-E** | Den dokumentierten Austausch der Bedieneinheit unter der bisherigen vollständigen Regel prüfen. Einen positiven Pfad nur dann als Red-Box-Befund zählen, wenn derselbe Vorgang zusätzlich den registrierten YubiKey und die frische Biometrie prüft. |

Die Bewertung beruht auf Hersteller- und Plattformunterlagen. Physischer Aufbau, Firmwareintegration und praktische Abnahme stehen aus.

## Quellen

- **ST-1** [STMicroelectronics · STM32U5G9J-DK2 Discovery kit](https://www.st.com/en/evaluation-tools/stm32u5g9j-dk2.html) · [UM3223 hardware manual](https://www.st.com/resource/en/user_manual/um3223-discovery-kit-with-stm32u5g9zj-mcu-stmicroelectronics.pdf)
- **ST-2** [STMicroelectronics · STM32CubeU5 security reference software](https://www.st.com/en/embedded-software/stm32cubeu5.html) · [AN5347 · Arm TrustZone on STM32](https://www.st.com/content/st_com/en/technical-documents/an5347-introduction-to-arm-trustzone-features-on-stm32l5-stm32u5-and-stm32u3-mcus-stmicroelectronics_asset/chunk-001-topic-an5347-trustzone.html)
- **NX-1** [NXP · i.MX RT700 and EdgeLock capabilities](https://www.nxp.com/products/i.MX-RT700) · [MCUXpresso · i.MX RT700 EVK display and USB configurations](https://mcuxpresso.nxp.com/mcuxsdk/latest/examples/_boards/mimxrt700evk/examples_shared_readme.html)
- **LX-1** [Ledger · Secure display architecture](https://developers.ledger.com/docs/device-app/explanation/ledger-os/hardware-architecture) · [Ledger Flex secure touchscreen](https://www.ledger.com/academy/topics/ledgersolutions/the-secure-touchscreen-secure-screens-for-ledgers-next-generation-devices) · [Ledger device app design guidelines](https://developers.ledger.com/docs/device-app/integration/design-guidelines/intro)
- **TR-1** [Trezor · Device passphrase behavior](https://trezor.io/guides/backups-recovery/advanced-wallets/what-is-a-passphrase) · [Trezor Safe 5 guide](https://trezor.io/guides/trezor-devices/trezor-safe-5/get-started-with-the-trezor-safe-5)
- **RE-1** [REINER SCT · cyberJack RFID komfort USB-C data sheet](https://www.reiner-sct.com/material/downloads/datenblatt/REINER-SCT-Datenblatt-cyberJack-RFID-komfort-USB-C.pdf)
- **GP-1** [GlobalPlatform · Trusted User Interface PP-Module](https://globalplatform.org/specs-library/trusted-user-interface-pp-module-v1-0-gpt_spe_142/)
- **OP-1** [OP-TEE · Core and shared memory](https://optee.readthedocs.io/en/latest/architecture/core.html#shared-memory) · [Trusted Applications](https://optee.readthedocs.io/en/latest/architecture/trusted_applications.html)
- **TLS-1** [RFC 8446 · TLS 1.3 and 0-RTT replay considerations](https://www.rfc-editor.org/rfc/rfc8446.html#section-8)
