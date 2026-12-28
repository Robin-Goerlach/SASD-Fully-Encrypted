# Fully-Encrypted

[English](./README.md)

Fully-Encrypted ist ein Open-Source-Projekt für die **lokale Verschlüsselung von Dateien und portablen Arbeitsbereichen**. Die Planung beginnt mit einer praktischen Frage: Wenn jemand einen gesperrten Container kopiert oder einen verlorenen Sicherungsdatenträger findet, was muss diese Person besitzen oder nachweisen, um ihn zu öffnen?

Beim Erstellen eines Containers wählt der Nutzer die Schutzstufe. Für einen einfachen Container genügt ein Passwort oder eine Passphrase. Für einen sensibleren Arbeitsbereich kann zusätzlich ein registrierter Hardware-Authentikator verlangt werden. Die **Red Box** ist die strengste geplante Stufe. Sie verlangt die Container-Passphrase, einen registrierten externen Hardware-Authentikator und eine frische Iris- oder Gesichtsprüfung. Die gewählte Freigaberegel soll auch dann greifen, wenn jemand den gesperrten Container kopiert oder aus einer Sicherung wiederherstellt.

**Projektstand.** Das Repository befindet sich in der Entwurfs- und Prüfphase. Es enthält Anforderungen, ein Bedrohungsmodell, Architekturentwürfe, eine Plattformbewertung und einen Laborplan. Eine nutzbare Verschlüsselungsanwendung und ein freigegebenes Containerformat stehen noch aus. Die dokumentierten Hardwarekombinationen sind Prüfkandidaten.

**Softwareentwicklung (28.12.2026).** S0-Machbarkeit ist geplant; der Umgebungs-Preflight war möglich, der echte Backend-Lauf ist blockiert. Linux/cryptsetup ist ein Laborkandidat, kein freigegebenes Format. Reguläres LUKS2 mit AES-XTS erfüllt die bestehenden Anforderungen an authentifizierte Nutzdaten nicht. Die Sicherheitsanforderungen bleiben verbindlich; nur synthetische Testdaten bis zur Abnahme.

## Für jeden Container die passende Schutzstufe

| Geplante Schutzstufe | Zum Öffnen erforderlich | Typischer Einsatz |
| --- | --- | --- |
| **Passwort oder Passphrase** | Das eigene Geheimnis des Containers. | Eine verschlüsselte Datei oder Sicherung, die auf unterstützten Systemen portabel bleiben soll. |
| **Hardwaregebunden** | Die Container-Passphrase und ein registrierter Hardware-Authentikator. | Ein Arbeitsbereich, dessen Entsperrung zusätzlich den Besitz eines registrierten Geräts voraussetzen soll. |
| **Hardwaregebunden mit Biometrie** | Die Container-Passphrase, ein registrierter Hardware-Authentikator und eine zugelassene frische biometrische Prüfung. | Ein Arbeitsbereich, für den der Nutzer Biometrie ausdrücklich zusätzlich vorschreibt. |
| **Red Box** | Die Container-Passphrase, ein registrierter **externer** Hardware-Authentikator mit aktiver Bestätigung und eine frische, zugelassene Iris- oder Gesichtsprüfung für denselben Vorgang. | Ein Arbeitsbereich, dessen Freigaberegel selbst bei einer vollständigen Kopie des gesperrten Containers greifen soll. Die Offline-Entsperrung ist auf einer registrierten, qualifizierten Plattform vorgesehen. |

Container lassen sich im Entwurf auch verschachteln. Der erste Umfang sieht einen äußeren Container mit mehreren unabhängigen inneren Containern vor. Jeder innere Container hat einen eigenen Datenschlüssel und eine eigene Freigaberegel. Beispielsweise kann ein äußeres Arbeitsarchiv eine innere Red Box für die wenigen Unterlagen enthalten, die Hardwarebindung und eine biometrische Prüfung erfordern.

Bei Biometrie muss immer zusätzlich die Container-Passphrase eingegeben werden. Für Gesichtserkennung ist ein zugelassener Sensorpfad erforderlich, der den Schutz gegen Täuschungen mit Fotos und aufgezeichneten Videos nachweist.

## Wie die Red Box den Schlüssel schützt

Die Anwendung kann die Aufforderung zum Entsperren anzeigen. Die Durchsetzung der Regel liegt bei der geschützten Komponente, die den Datenschlüssel verwahrt. Der Entwurf für die Red Box sieht dafür eine lokale, hardwaregestützt isolierte Komponente vor. Sie prüft alle drei Faktoren für dieselbe Box und denselben Vorgang und gibt den Zugriff auf authentifizierte Daten für die Sitzung frei. Der unverpackte Datenschlüssel bleibt innerhalb der geschützten Grenze.

Als Referenz für das Labor dienen ein **NXP i.MX 8M Plus EVK, OP-TEE und externe YubiKeys**. Für Passphraseneingabe und vertrauenswürdige Bestätigung soll zuerst eine getrennte, gepaarte Bedieneinheit geprüft werden. Für Gesicht und Iris werden Sensoren betrachtet, deren Ergebnis die geschützte Komponente als frisch verifizieren kann. Die konkrete Bedieneinheit, die Sensorintegration und die vollständige Offline-Freigabekette sind noch nachzuweisen. Laborplan und Vertrauenspfade legen fest, woran der Nachweis gemessen wird.

![Konzeptgrafik der Red-Box-Bedieneinheit mit geschützter Eingabe, maskierter Container-Passphrase und lokaler Tastatur](./docs/assets/red-box-passphrase-concept.png)

*Konzeptansicht der geschützten Passphraseneingabe auf der separaten Bedieneinheit. Weiter übergibt die Eingabe für den aktuellen Vorgang. Die Red Box verlangt zusätzlich den registrierten YubiKey und frische Biometrie.*

## Schutzumfang und Wiederherstellung

- **Gesperrte Daten.** Das Modell erfasst lokale Containerdateien und verschlüsselte Sicherungen, auch bei Kopien auf einem System unter fremder Kontrolle. Die Integrität einer Version und der Nachweis, dass sie die neueste ist, sind getrennte Schutzziele.
- **Geöffnete Arbeitsbereiche.** Während einer Sitzung verarbeitet das autorisierte Endgerät Klartext. Seine Vertrauenswürdigkeit ist dabei entscheidend. Auszüge, Exporte und andere Kopien außerhalb eines Containers brauchen eigenen Schutz.
- **Verlust und Ersatz.** Eine geprüfte verschlüsselte Sicherung hilft, die Containerdatei wiederherzustellen. Hardwaregebundener Zugriff kann zusätzlich eine funktionsfähige registrierte Komponente oder einen vorab eingerichteten Ersatz voraussetzen. Beim dauerhaften Verlust eines Pflichtfaktors oder der gebundenen Freigabekomponente kann der Zugriff verloren gehen.
- **Metadaten und Biometrie.** Äußere Metadaten wie Dateigrößen können sichtbar bleiben. Der biometrische Abgleich der Red Box ist lokal in einer geschützten Komponente vorgesehen. Rohbilder und Vorlagen gehören weder in Dateien und Sicherungen von Fully-Encrypted noch in Diagnoseprotokolle.

Die langfristige Recherche betrachtet auch verschlüsselte Volumes und andere Formen der plattformübergreifenden Speicherverschlüsselung. Der aktuelle Entwurf beginnt mit lokal entschlüsselbaren Containerdateien. Dafür lassen sich Schutz, Schlüsselverwaltung und Wiederherstellung gemeinsam spezifizieren und prüfen.

## Wegweiser durch die Dokumentation

| Wenn du wissen möchtest | Dokument |
| --- | --- |
| Welche Schutzstufen der Nutzer wählen kann und welche Prüfungen die Red Box verlangt | [Schutzstufen und Red Box](./docs/de/Fully-Encrypted-Schutzstufen.de.md) |
| Gegen welche Bedrohungen der Entwurf schützen soll und wo seine Grenzen liegen | [Bedrohungsmodell](./docs/de/Fully-Encrypted-Bedrohungsmodell.de.md) |
| Welche Komponenten Daten verarbeiten, Faktoren prüfen und Schlüssel verwalten | [Architektur und Schlüsselfreigabe](./docs/de/Fully-Encrypted-Architektur.de.md) |
| Welche Plattformen und Geräte als Kandidaten für den Offline-Betrieb infrage kommen | [Offline-Plattformprüfung](./docs/de/Fully-Encrypted-Red-Box-Plattformen.de.md) |
| Wie der Laboraufbau aussieht, welche Sensoren verglichen werden und was zu prüfen ist | [Testaufbau und Sensorvergleich](./docs/de/Fully-Encrypted-Red-Box-Testaufbau.de.md) |
| Wie Passphrase und Nachweis frischer Biometrie geschützt bis in OP-TEE gelangen sollen | [Vertrauenspfade bis in OP-TEE](./docs/de/Fully-Encrypted-Red-Box-Vertrauenspfade.de.md) |
| Wie die STM32-Bedieneinheit offline gekoppelt und abgenommen werden soll | [STM32-Laboraufbau für die Red Box](./docs/de/Fully-Encrypted-Red-Box-STM32-Laboraufbau.de.md) |
| Welche vorhandenen Verschlüsselungssysteme als Referenz untersucht wurden | [Referenzstudie zu Verschlüsselungssoftware, Englisch](./docs/en/ENCRYPTION-SOFTWARE-REFERENCE.md) |
| Wie die Softwareentwicklung bis zum historischen Funktionsumfang geplant wird | [Software-Roadmap und TrueCrypt-Matrix](./docs/de/Fully-Encrypted-Software-Roadmap.de.md) |
| Welcher Volume-Backend-Kandidat und welche Integritätsgrenze für S0 gelten | [ADR-SW-001 – Backend und Sicherheitsgrenzen](./docs/de/Fully-Encrypted-Software-Backend.de.md) |
| Was im ersten Labor-Preflight beobachtet wurde und wie der echte Test nachgeholt wird | [S0-Laborbefund und nächster S1-Schnitt](./docs/de/Fully-Encrypted-S0-Labor.de.md) |
| Welche Themen in Strategie, Software und Red-Box-Hardware gehören | [Chat-Zuständigkeiten und Initialisierungsprompts](./docs/de/Fully-Encrypted-Chat-Zustaendigkeiten.de.md) |

Die geplante Reihenfolge beginnt mit dem portablen Passwort- oder Passphrasencontainer und einer nachgewiesenen Wiederherstellung. Hardwaregebundene Stufen folgen, sobald ihre Freigaberegeln überprüft sind. Die Red Box setzt einen Nachweis für die gesamte Kette voraus, von geschützter Eingabe und Erfassung über die Schlüsselverwahrung bis zur Offline-Wiederherstellung.

## Mitwirken

Rückmeldungen zu Anforderungen, Bedrohungsmodell, Hardwareannahmen und Abnahmekriterien sind willkommen. Bei Hardwarebefunden hilft die klare Zuordnung zu Herstellerangaben, Ergebnissen eines Einzeltests oder Nachweisen für die gesamte Vertrauenskette. Relevante Modell-, Firmware-, SDK- und Plattformstände sowie die Quelle machen einen Befund nachvollziehbar. Für öffentlich geteilte Beispiele eignen sich synthetische Testdaten. Zugangsdaten und biometrisches Material gehören nicht in öffentliche Berichte.

## Lizenz

Das Repository steht unter der [MIT-Lizenz](./LICENSE).
