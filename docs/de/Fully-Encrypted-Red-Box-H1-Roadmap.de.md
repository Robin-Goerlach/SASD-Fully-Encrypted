# Fully-Encrypted – Red Box: Hardwareunabhängige H1-Roadmap

**28. Dezember 2026 · Freigegeben für den Beginn von H1.1; H1.2–H1.5 bleiben Entscheidungsschranken**

[English](../en/Fully-Encrypted-Red-Box-H1-Roadmap.en.md)

## Ausgangslage und Entscheidung

Der Eigentümer hat bestätigt, dass weder das STM32U5G9J-DK2 noch das NXP 8MPLUSLPD4-EVK vorhanden ist. Die physische Laborbereitschaft aus [H0](./Fully-Encrypted-Red-Box-H0-Laborbereitschaft.de.md) ist damit blockiert; Kabel, Boardrevisionen und konkrete Ziel-Build-Umgebungen bleiben unbestätigt. Das verhindert nicht die Vorarbeit mit QEMU. Das Repository heißt jetzt [SASD-Fully-Encrypted](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted). [Ursprünglicher Hardware-Auftrag](./Fully-Encrypted-Initialisierungsprompt-Hardware.de.md) und [Zuständigkeiten](./Fully-Encrypted-Chat-Zustaendigkeiten.de.md) gelten weiterhin. Die Aktualisierung ändert weder Schutzstufen noch Produktanforderungen.

H1 wird in fünf kleine, einzeln überprüfbare Abschnitte zerlegt. Der [Offline-Kopplungs-PoC](./Fully-Encrypted-Red-Box-Offline-Kopplung-PoC.de.md), der [STM32-Laboraufbau](./Fully-Encrypted-Red-Box-STM32-Laboraufbau.de.md) und der [OP-TEE/TLS-Quellbefund](./Fully-Encrypted-Red-Box-OP-TEE-TLS-und-Biometrieschutz.de.md) bleiben maßgeblich. Alle virtuellen Tests nutzen ausschließlich synthetische Daten.

| Paket | Ziel | Nachweis zum Abschluss | Abhängigkeit |
| --- | --- | --- | --- |
| [H1.1 – Virtuelle Entwicklungsumgebung](./Fully-Encrypted-Red-Box-H1-1-QEMU.de.md) | Gepinnte OP-TEE-Referenz auf QEMU ARMv8-A booten; minimale eigene Benutzer-TA mit normalem Client aufrufen | Aufgelöster Manifeststand, Toolchains, Build, TA-UUID und Artefakthashes; OP-TEE-Basistest, positive und negative TA-Aufrufe, getrennte Normal-/Secure-World-Laufbelege | Keine Boards, kein TLS |
| H1.2 – TLS-Integration | Vollständigen, gepflegten TLS-1.3-Server in Benutzer-TA integrieren | TL-01–05: Konfiguration, TLS/X.509/PSA, eindeutige Symbolzuordnung, Linkmap, Entropie/Schlüssel-/Zeitdienste, Ressourcen | H1.1 bestanden; neuer begrenzter Auftrag |
| H1.3 – Virtuelle Offline-Kopplung | Host-Testclient ersetzt STM32 ausschließlich funktional; Linux relayt TLS-Bytes | Beidseitige Identitätsprüfung mit Laborzertifikaten; eine frische synthetische Operation; PC-01–05 entsprechend virtueller Topologie, insbesondere Negativ-/Abbruchfälle, keine externe Netzwerkabhängigkeit im Prüflauf | H1.2 bestanden |
| H1.4 – Zielplattform-Builds | NXP-BSP mit passendem TA-Devkit und STM32CubeU5 mit konkreter ARM-Firmware-Toolchain bauen | NXP-spezifischer Build und STM32-Firmware-Build, genaue Revisionen/ABI, Hashes/Linkmaps, offene plattformspezifische Dienste. Ein Cross-Build ist kein Zielhardware-Lauf | H1.3 bestanden; keine Boards nötig für Build |
| H1.5 – Physische Offline-Kopplung | EVK J7 → STM32 CN2; vollständiger TLS-1.3-Handshake plus synthetische Operation | Vollständige ursprüngliche PC-01–05-Abnahme auf beiden vorgesehenen Boards; Endpunktplatzierung, strom-/USB-/bootbezogene Nachweise | H1.4 bestanden; beide Boards und H0-Startvoraussetzungen erfüllt |

## H1.1-Abnahmegrenze

Referenz ist zunächst Upstream-OP-TEE 4.11.0 mit QEMU-v8-Manifest, nicht der NXP-Fork. Gleichlautende Versionsnummern bedeuten keine identische Konfiguration. Die spätere NXP-Integration bleibt ein eigener Nachweis. Die [offizielle QEMU-Anleitung](https://optee.readthedocs.io/en/latest/building/devices/qemu.html#qemu-v8) beschreibt die Referenzumgebung. Die [Voraussetzungen](https://optee.readthedocs.io/en/stable/building/prerequisites.html) sind für den jeweiligen Build-Rechner zu prüfen.

H1.1 gilt erst als bestanden, wenn Baseline und eigener Benutzer-TA-Aufruf in der emulierten Umgebung kompiliert und ausgeführt wurden und die dokumentierten Negativfälle abgelehnt wurden. Ein native Host-Test oder eine statische Prüfung ist kein Ersatz. Jede Abweichung, fehlende Ressource oder nicht ausführbare Prüfung wird als offen/blockiert protokolliert. Der QEMU-Host kann die Emulation kontrollieren; damit ist kein physischer Schutz, keine sichere Bootkette, keine RPMB-Qualifikation und keine Produktfreigabe nachgewiesen. Die TA implementiert in H1.1 weder TLS noch Freigaben, echte Schlüssel, Passphrasen, Container oder Sensorlogik.

H2–H4 und Herstellerfragen bleiben unverändert. Kein Eingriff in den unabhängig entwickelten Software-Container und keine Bestellung, irreversible Provisionierung oder Geräteänderung. Erst ein nachgewiesener Abschluss von H1.1 eröffnet H1.2.
