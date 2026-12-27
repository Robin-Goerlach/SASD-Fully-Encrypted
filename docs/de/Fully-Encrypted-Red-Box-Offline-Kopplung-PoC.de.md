# Fully-Encrypted – Minimaler PoC für die Offline-Kopplung

**Stand 27. Dezember 2026 · Prüfplan, keine Implementierung**

[English version](../en/Fully-Encrypted-Red-Box-Offline-Pairing-PoC.en.md)

## 1. Welche Frage der PoC beantwortet

Können das **STM32U5G9J-DK2** und eine **Trusted Application (TA) in OP-TEE auf dem i.MX 8M Plus** nach vorheriger Registrierung ohne Netz eine **beidseitig authentisierte TLS-1.3-Verbindung** aufbauen, während Linux ausschließlich den Transport übernimmt?

Für den Nachweis genügen **ein registriertes Gerätepaar, ein Kabel, ein vollständiger Handshake und ein einzelner synthetischer Testaustausch**. Die Nutzdaten des PoC sind **ausschließlich synthetisch**. Echte Container-Passphrasen, Datenschlüssel und biometrische Daten bleiben der späteren Gesamtintegration vorbehalten. YubiKey, Sensor und die Anzeige des endgültigen Entsperrablaufs sind für diesen Lauf nicht erforderlich. Ein erfolgreicher Lauf belegt die Kopplung im getesteten Laborstand. Er ersetzt weder die Qualifikation der geschützten Eingabe noch die Abnahme der drei Faktoren. Maßgeblich sind KP-01 bis KP-05 und ST-A03 bis ST-A05 im [STM32-Laboraufbau](./Fully-Encrypted-Red-Box-STM32-Laboraufbau.de.md) sowie die [Vertrauenspfade](./Fully-Encrypted-Red-Box-Vertrauenspfade.de.md).

## 2. Bausteine

| Baustein | Minimale Aufgabe |
| --- | --- |
| **PO-01 · Zwei Boards und USB** | **STM32U5G9J-DK2** als TLS-Client, **i.MX 8M Plus EVK** mit OP-TEE als TLS-Server. STM32-Anwendungsport **CN2** mit EVK-Hostport **J7** verbinden und die Stromversorgung nach dem STM32-Laborplan prüfen. Für den ersten Lauf reicht der direkte Anschluss. (ST-1) |
| **PO-02 · STM32-Firmwarebasis** | Einen für das DK2 geeigneten STM32CubeU5-Stand festschreiben. Benötigt werden USB-Gerätetransport, ein TLS-1.3-Client, Zugriff auf den lokalen Laboridentitätsschlüssel, Zufallsquelle und definierte Zeitbasis. USB CDC ACM ist der erste Kandidat für einen zuverlässigen Bytestrom. Der Anschluss verhält sich weder als Tastatur noch als Netzwerkadapter für den PoC. (ST-1) |
| **PO-03 · OP-TEE-Basis und separate PoC-TA** | NXP-BSP und passendes TA-Devkit aus demselben Build-Stand. Die PoC-TA übernimmt TLS-Server, Peer-Prüfung, kurze Testvorgänge und Ausgabe eines synthetischen Ergebnisses. Der TLS-Zustand bleibt in der TA. Die TA bietet ausschließlich die für den Kopplungstest vorgesehenen Operationen an. (OP-1) |
| **PO-04 · Linux-Transportprozess** | Verbindet den USB-Bytestrom über die OP-TEE-Client-API mit der TA. Er transportiert TLS-Daten in beide Richtungen mit begrenzten Puffern und behandelt Rückstau, Teilübertragungen und Verbindungsende. Er enthält keinen TLS-Endpunkt und besitzt weder die Laboridentitätsschlüssel noch die Sitzungsgeheimnisse. USB-Paketgrenzen gelten nicht als Nachrichten- oder TLS-Grenzen. (OP-1, MT-1) |
| **PO-05 · Gepflegte TLS-Bibliothek für beide Endpunkte** | **Mbed TLS** ist erster Portierungskandidat. Vor Auswahl einen gepflegten Patchstand, die konkrete Konfiguration, gegenseitige X.509-Prüfung im TLS-1.3-Client und -Server, I/O-Callbacks, Zufall, Zeit, Schlüsselnutzung und Speicherbedarf auf beiden Zielen bestätigen. Vorhandener Mbed-TLS-Kryptocode im OP-TEE-Kern belegt keine vollständige TLS-Serverfunktion in einer TA. (OP-1, MT-1) |
| **PO-06 · Offline-Laborregistrierung** | Ein hierfür reservierter Registrierungsplatz mit einer lokalen Labor-CA, zwei unterschiedlichen Endpunktidentitäten und einem nachvollziehbaren Registrierungsdatensatz. Die Endpunkte erhalten den erwarteten öffentlichen Schlüssel und die Rolle des jeweils anderen Geräts über die verifizierte Laborregistrierung. Der private CA-Schlüssel bleibt am Registrierungsplatz. |
| **PO-07 · Testmittel und Belege** | Eine bekannte Paarung, getrennte Laboridentitäten für Negativfälle, eine kleine synthetische Nachricht und dokumentierte Verbindungsabbrüche. Aufgezeichnet werden Versionen, öffentliche Fingerabdrücke, Zustandswechsel und Resultate. Ein Arduino kann als unabhängiger Taster- oder Messhelfer dienen. |

**Erste Machbarkeitsprüfung.** Vor dem Geräteversuch am ausgewählten TA-Devkit feststellen, welche Teile des TLS-Stacks tatsächlich in der TA link- und lauffähig sind, welche Plattformdienste fehlen und ob es eine sichere Zufallsquelle und eine geeignete Zeitbasis gibt. Der geschützte TLS-Endpunkt darf nur an dem vorgesehenen Ort ausgeführt werden. Wenn der TLS-1.3-Server in der TA nicht bereitgestellt werden kann, ist der Kopplungsnachweis blockiert. Ein erfolgreicher USB-Funktionstest kann davon getrennt protokolliert werden. (OP-1, MT-1)

## 3. Minimales Kopplungsprofil

1. **Ein Paar vorab registrieren.** STM32 und TA verwenden verschiedene Laboridentitäten. Jeder Endpunkt prüft auf seiner Seite Zertifikatskette, Gültigkeit, Rolle und den ausdrücklich registrierten öffentlichen Schlüssel der Gegenstelle. Die Zertifikate sind für ihre jeweilige TLS-Rolle ausgestellt. Die Prüfung umfasst die erwartete Serveridentität auf dem STM32 und die erwartete Clientidentität in der TA. Eine fremde Identität bleibt auch dann abgelehnt, wenn ihr Zertifikat von derselben Labor-CA stammt. USB-Kennung, Gerätealias und eine beim ersten Kontakt vom Host gelieferte Identität begründen kein Vertrauen. (TLS-1)
2. **Beidseitig authentisierten TLS-1.3-Kanal aufbauen.** Die Handshakes werden in der STM32-Firmware und der PoC-TA ausgeführt. Linux leitet ausschließlich TLS-Daten zwischen beiden weiter. Der PoC verwendet weder Early Data noch Sitzungswiederaufnahme oder Versionsrückfall. Netz, Online-Identitätsdienst und Online-Zertifikatsprüfung sind für den Lauf nicht vorgesehen. Registrierungsstand und Zertifikatszeit werden lokal geprüft. Eine unsichere Uhr wird als offene Nachweisfrage protokolliert, ohne die Gültigkeitsprüfung auszuschalten. (OP-1, TLS-1)
3. **Einen synthetischen Vorgang abschließen.** Nach vollständiger gegenseitiger Authentisierung erzeugt die TA eine frische, einmalig verwendbare Referenz für einen Testvorgang. Sie sendet den Testauftrag über den geschützten Kanal. Der STM32 beantwortet ihn mit einem festen synthetischen Prüfwert für genau diese Referenz. Die TA wertet ihn einmal aus und meldet anschließend nur den Prüfstatus an das Labor. Der Austausch repräsentiert noch keine Containerfreigabe. Ein zweiter Lauf beginnt nach Abschluss oder Abbruch mit einem neuen Handshake und einem neuen Vorgang.
4. **Laborvertrauen offen ausweisen.** Idealerweise werden Schlüssel an den Endpunkten erzeugt und nur dort genutzt. Sind für den ersten Funktionslauf besondere Labor-Testschlüssel nötig, werden Herkunft, Zugriff und Ablage dokumentiert. Ein offener Debugstand, ein Testschlüssel oder eine lediglich kontrollierte Laborzeit können einen Funktionstest ermöglichen. Die Nicht-Exportierbarkeit der Geräteschlüssel und der zugelassene Gerätestand erfordern eigene Nachweise. Eine fehlende oder unplausible Zeitbasis blockiert den Nachweis der Offline-Zertifikatsgültigkeit.

## 4. Prüffälle und Auswertung

| ID | Prüffall | Erwartung |
| --- | --- | --- |
| **PC-01 · Endpunkte und Transport** | Buildzuordnung und Herkunft der laufenden Komponenten prüfen. Den synthetischen Austausch über den USB-Transport beobachten. | Der STM32-Client und die TA sind die TLS-Endpunkte. In Linux und seinem Shared Memory liegen nur Transportdaten und freigegebene Prüfstatus vor. Dieser Befund wird mit Artefakt- und Schnittstellenprüfung belegt. Ein verschlüsselter Mitschnitt allein lokalisiert den TLS-Endpunkt nicht. |
| **PC-02 · Bekanntes Paar offline** | Vorregistrierte Endpunkte nach Kaltstart mit getrennten Netzverbindungen verbinden. | TLS 1.3 bestätigt beide erwarteten Identitäten. Genau ein aktueller synthetischer Vorgang endet erfolgreich, ohne Zugriff auf einen Netzwerkdienst. |
| **PC-03 · Falsche Gegenstelle** | STM32 und TA getrennt jeweils mit einer nicht registrierten Laboridentität prüfen, einschließlich eines anderen gültigen Zertifikats derselben Labor-CA. | Beide Endpunkte verweigern in der jeweiligen Richtung den synthetischen Austausch. Fehlender Peer-Nachweis führt weder zu einem anonymen Kanal noch zu einem anderen Zertifikatsprofil. |
| **PC-04 · Abbruch und Wiederanlauf** | Verbindung im Handshake und während des Testvorgangs trennen. Danach neu verbinden und einen alten Testbezug als kontrollierten Negativfall prüfen. | Der unterbrochene Vorgang wird verworfen; alter Bezug liefert keinen Erfolg. Die bekannte Paarung kann danach über einen neuen vollständigen Handshake mit frischer Referenz wieder arbeiten. |
| **PC-05 · Gültigkeit und Ressourcen** | Den dokumentierten lokalen Zertifikatszeitbezug und einen abgelaufenen Laborbeleg prüfen. Zeit für den Handshake, Speicherbedarf und Zustand nach wiederholten Abbrüchen messen. | Die Labor-Zertifikatsprüfung bleibt aktiv und weist den abgelaufenen Fall ab. Ressourcenbedarf und Fehlerzustände bleiben messbar und begrenzt. Ein fehlender vertrauenswürdiger Zeitbezug ist ein eigener offener Befund. |

**Abschlusskriterium.** Der minimale Kopplungs-PoC ist funktional bestanden, wenn der positive Offline-Lauf und die kontrollierten Ablehnungen reproduzierbar sind und die Endpunktplatzierung belegt ist. Liegt nur ein USB-Test, ein Desktop-TLS-Test oder ein TLS-Endpunkt außerhalb der TA vor, ist die Kopplung nicht nachgewiesen. Der Funktionsbefund erlaubt die weitere Integration im Labor. Für die spätere Red Box fehlen weiterhin die Nachweise zu geschützter Ein-/Ausgabe, nicht exportierbarer Schlüsselbindung an den zugelassenen Gerätestand, geschütztem Zustand und der vollständigen gemeinsamen Prüfung aller drei Faktoren.

## 5. Rolle von Arduino

| Einsatz | Einordnung |
| --- | --- |
| **Vorhandener Arduino Uno R3 oder Uno R4 Minima** | Für einen separaten Labortaster, eine sichtbare Statusanzeige oder Zeitmessung im Funktionstest geeignet. Er beobachtet nur öffentliche Testereignisse wie „Lauf gestartet“ und „Lauf beendet“. Eine Arduino-LED ist kein vertrauenswürdiger Red-Box-Indikator. (AD-1) |
| **Arduino Nano 33 IoT** | Arduino dokumentiert einen Sicherheitschip. Das ist ein Baustein für eigene Experimente mit Geräteidentitäten. Die Dokumentation belegt keinen vollständigen geschützten Passphrasen-, Anzeige- und OP-TEE-Kanal für die Red Box. Ein zusätzliches Board würde für diesen PoC keine Pflichtlücke schließen. (AD-2) |
| **Arduino-IDE oder STM32duino für das DK2** | Der Hersteller beschreibt Arduino-kompatible Erweiterungsanschlüsse. Das beschreibt die Erweiterungsanschlüsse. In der geprüften STM32duino-Boardliste ist das genaue STM32U5G9J-DK2 nicht als unterstütztes Board aufgeführt. TrustZone, Firmware und Eingabe wären als eigener Integrationsstand zu qualifizieren. Für die Referenzfirmware ist STM32CubeU5 vorgesehen. (ST-1, AD-3) |

**Kleinster sinnvoller Start.** STM32-DK2, i.MX 8M Plus EVK, passendes USB-Datenkabel, STM32CubeU5, NXP-BSP mit passendem TA-Devkit, TLS-Bibliothek, kleiner Linux-Transportprozess und ein Paar vorab registrierter Laboridentitäten. Arduino bleibt optional und außerhalb des Vertrauenspfads.

## Quellen

- **ST-1** [STMicroelectronics · UM3223, STM32U5G9J-DK2 hardware manual](https://www.st.com/resource/en/user_manual/um3223-discovery-kit-with-stm32u5g9zj-mcu-stmicroelectronics.pdf) · [STM32CubeU5](https://www.st.com/en/embedded-software/stm32cubeu5.html)
- **OP-1** [OP-TEE · Trusted Applications and TA devkit](https://optee.readthedocs.io/en/latest/building/trusted_applications.html) · [Core and shared memory](https://optee.readthedocs.io/en/latest/architecture/core.html#shared-memory) · [Cryptographic implementation](https://optee.readthedocs.io/en/latest/architecture/crypto.html)
- **MT-1** [Mbed TLS · Porting to a new environment](https://mbed-tls.readthedocs.io/en/latest/kb/how-to/how-do-i-port-mbed-tls-to-a-new-environment-OS/) · [Mbed TLS 3.6.8 release](https://github.com/Mbed-TLS/mbedtls/releases/tag/mbedtls-3.6.8)
- **TLS-1** [RFC 8446 · TLS 1.3](https://www.rfc-editor.org/rfc/rfc8446.html) · [RFC 9325 · Recommendations for secure TLS and DTLS use](https://www.rfc-editor.org/rfc/rfc9325.html)
- **AD-1** [Arduino · UNO R3](https://docs.arduino.cc/hardware/uno-rev3/) · [UNO R4 Minima](https://docs.arduino.cc/hardware/uno-r4-minima/)
- **AD-2** [Arduino · Nano 33 IoT](https://docs.arduino.cc/hardware/nano-33-iot/)
- **AD-3** [STM32duino · Supported boards](https://stm32duino.github.io/dev/supported-boards/)
