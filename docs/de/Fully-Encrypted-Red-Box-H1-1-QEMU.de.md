# Fully-Encrypted – Red Box H1.1: virtuelles OP-TEE-Labor

**28. Dezember 2026 · Implementierung des Laborprobes vorbereitet; echter QEMU-Lauf noch nicht nachgewiesen**

[English](../en/Fully-Encrypted-Red-Box-H1-1-QEMU.en.md) · [H1-Roadmap](./Fully-Encrypted-Red-Box-H1-Roadmap.de.md) · [Laborquellen](../../hardware/red-box/h1.1)

## Ziel und abgegrenzter Stand

H1.1 ist ein isoliertes, synthetisches Ausführungsexperiment. Die Benutzer-TA mit UUID 7d1de9b2-7c90-4e6d-935d-275ca29184b7 hat genau einen Probekommando-ID-Wert und nimmt ausschließlich einen bekannten öffentlichen Testwert entgegen. Sie antwortet mit einem festgelegten öffentlichen Wert. Sie verwirft falsche Parameterarten, falsche Werte und unbekannte Kommandos. Der Linux-Testclient prüft die Antwort und verlangt bei den Negativfällen den Fehler aus der Trusted Application, nicht nur irgendeinen Fehler. Es gibt keine Freigabefunktion, kein Anwendungsprotokoll, keine Kryptografie und keine realen Geheimnisse. Nicht mit dem produktiven Datei-Container oder späterem H1.2-Code verwechseln.

## Festgelegte Referenz und reproduzierbarer Lauf

- [OP-TEE Manifest 4.11.0](https://github.com/OP-TEE/manifest/blob/b95d496b47c6548e3e196adad75e78bde115a18c/qemu_v8.xml); Manifest-Commit b95d496b47c6548e3e196adad75e78bde115a18c wird vor Synchronisation geprüft; die aufgelösten Unterprojekt-Commits werden gespeichert. QEMU ARMv8-A (virt), 64-Bit Linux und Benutzer-TA. Kein NXP-BSP und kein STM32-Emulator. Die Übereinstimmung der Versionsnummer mit dem geplanten NXP-Fork ist kein ABI-Nachweis.
- Die offiziellen [Voraussetzungen](https://optee.readthedocs.io/en/stable/building/prerequisites.html) und [QEMU-v8-Anleitung](https://optee.readthedocs.io/en/latest/building/devices/qemu.html#qemu-v8) dienen als Basis. Der [Buildroot-Beispielpaketmechanismus](https://github.com/OP-TEE/build/blob/4.11.0/br-ext/package/optee_examples_ext/optee_examples_ext.mk) integriert das eigene Probe-Verzeichnis in einem frischen, temporären Upstream-Baum. Der Projektbaum wird nicht in den Upstream-Baum zurückgeschrieben.
- Die geprüfte [Upstream-Toolchain-Regel](https://github.com/OP-TEE/build/blob/4.11.0/toolchain.mk) enthält einen Download mit deaktivierter TLS-Zertifikatsprüfung. Das Skript ersetzt ausschließlich diese erwartete Regel im temporären Build durch einen HTTPS-Download mit aktiver Prüfung; unerwartete Abweichung bricht ab. Die Patch-Differenz und die heruntergeladenen Archive werden gehasht bzw. dokumentiert. Das ersetzt keine unabhängige Hersteller-Integritäts- oder Supply-Chain-Qualifikation.
- Rust, fTPM, Xen, SPMC und Host-Verzeichnisfreigaben sind für diese Laborkonfiguration nicht nötig und werden nicht aktiviert. Der Gast bekommt eine RNG-Quelle für die allgemeine OP-TEE-Funktion und keine Netzwerkkarte. Netzwerkzugang des Build-Rechners ist für Quellen und Abhängigkeiten notwendig. Die internen OP-TEE-Test-PTAs sind ausschließlich für das Labor aktiviert.
- Kein Aufruf auf einem produktiven System und keine Rechteerhöhung durch das Laborskript. Die GitHub-Actions-Alternative ist ausschließlich für Standardrunner eines öffentlichen Repositorys vorgesehen, auf zwei Stunden begrenzt, mit Leserechten und ohne Geheimnisse, Caches oder Artefakt-Uploads. Die Ubuntu-Paketinstallation erfolgt auf dem kurzlebigen CI-Runner. Ein Lauf kann an Netzwerk, verfügbarem Platz oder Upstream-Abhängigkeiten scheitern.

### Bedienung auf einem vorbereiteten Linux-x86-64-Build-Rechner

Vom Projektstamm aus (passende Abhängigkeiten gemäß Herstellerdokumentation installieren; siehe auch den CI-Workflow):

```sh
bash hardware/red-box/h1.1/run-qemu.sh --preflight
JOBS=4 bash hardware/red-box/h1.1/run-qemu.sh "$HOME/sasd-h11-build"
```

Das Zielverzeichnis muss leer sein, außerhalb des Laborquellverzeichnisses liegen und sollte sich außerhalb des Git-Repositorys befinden; Pfade ohne Leerzeichen/Shell-Metazeichen verwenden. Für den vollständigen Upstream-Build genügend freien Plattenplatz und RAM vorsehen. Der Preflight prüft wesentliche Kommandos und zeigt den freien Speicher; er ersetzt die dokumentierte Hersteller-Prerequisite-Liste nicht. Ein neuer Versuch verwendet ein neues Verzeichnis; kein automatisches Löschen früherer Befunde.

### Befunde und Abnahme

| Prüfung | Erwarteter Nachweis | Stand bei Vorbereitung |
| --- | --- | --- |
| H11-01 – Provenienz und Build | Manifest und aufgelöste Revisionen, Toolchain-Versionen/Hashes, TA-/Client-/Boot-/Rootfs-Hashes, Linkmap-Hash | Ausführung offen |
| H11-02 – Boot und Baseline | QEMU startet, Linux-Login, OP-TEE `xtest 1001` (Core self tests) beendet sich erfolgreich und wird nicht wegen fehlender Test-PTA übersprungen | Nicht ausgeführt |
| H11-03 – Benutzer-TA | Client ruft UUID auf, erwarteter Wert wird zurückgegeben; Secure-World-Marker der eigenen TA | Nicht ausgeführt |
| H11-04 – Negativfälle | Falscher Wert, falsche Parameterart, unbekanntes Kommando: jeweils erwarteter Fehler mit TA-Herkunft; Client meldet Erfolg nur nach allen vier Fällen | Nicht in QEMU ausgeführt |
| H11-05 – lokale Vorprüfung | Bash-/YAML-Struktur und Tcl-Vollständigkeit; nativer C-Build mit strikten Warnungen und Mock der TEE-APIs; vier synthetische Fälle | Bestanden als Vorprüfung, **kein TA-/QEMU-Nachweis** |
| H11-06 – Abschluss | Alle H11-01 bis H11-04 erfüllt, beide getrennten Konsolenlogs und Exitstatus nachvollziehbar | Offen |

Lokaler Befund am 28.12.2026: Debian 13/x86-64, GCC und Bash vorhanden, QEMU/ARM-Cross-Compiler und mehrere erforderliche Werkzeuge nicht verfügbar. Kein sudo verfügbar; GitHub-Clone scheiterte an Zertifikatsprüfung, Debian-Paketquellen am Verbindungs-Timeout. Der Preflight schlägt erwartungsgemäß fehl. Der lokale native Versuch verwendete den echten OP-TEE-4.11.0-Clientheader, eine temporäre API-Nachbildung und den eigenen Host-/TA-C-Code; alle vier Fälle waren erfolgreich. Dies ist eine Prüfung der C-Logik, keine echte TEE-Ausführung. Bash-Syntax, Tcl-Strukturvollständigkeit und Workflow-YAML wurden lokal geprüft. Eine echte Expect-/Buildroot-/QEMU-Ausführung ist nicht daraus abzuleiten.

Der Runner schreibt Manifest, öffentliche Prüfsummen, Versionsangaben, Patch, Linkmap-Hashes, Konsolenlogs und Exitstatus unter `evidence/`. Auf CI werden nur Manifest, Hashes und begrenzte Log-Auszüge ausgegeben; keine Build-Images oder Schlüssel gespeichert. Ein tatsächlicher CI-Run und sein eindeutiges Ergebnis sind als eigener Laufbefund nachzutragen, nicht als bestandene Prüfung aus dem Workflow-Quelltext abzuleiten.

**H1.1 bleibt offen, bis der Original-Build und die Laufnachweise vorliegen. H1.2 wird nicht begonnen.**

## Erster CI-Lauf

[Workflow-Lauf #1](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted/actions/runs/52277912157) wurde durch den Push von [`1d6dd946fbe4c5edf719e4e0cac80c45fb6e4ebc`](https://github.com/Robin-Goerlach/SASD-Fully-Encrypted/commit/1d6dd946fbe4c5edf719e4e0cac80c45fb6e4ebc) gestartet. Status beim Abruf: `in_progress`. Dieser Befund ist eine Momentaufnahme, kein Abnahmenachweis; der verlinkte Lauf zeigt den aktuellen Status. Keine erneute Ausführung durch diese reine Dokumentationsänderung.
