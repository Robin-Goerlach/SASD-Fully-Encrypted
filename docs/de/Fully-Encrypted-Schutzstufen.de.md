# Fully-Encrypted – Schutzstufen und Red Box

**Stand 27. Dezember 2026 · Geprüfter Anforderungsentwurf**

## 1. Geltungsbereich

Diese Anforderungen gelten für lokal entschlüsselbare Containerdateien und ihre verschlüsselten Sicherungskopien. Der Nutzer wählt für jeden Container beim Verschlüsseln die Freigaberegel. Sie gilt für alle unterstützten Wege zum Öffnen und Wiederherstellen. Der Entwurf betrachtet insbesondere eine Kopie des gesperrten Containers, die auch außerhalb der ursprünglichen Anwendung vorliegen kann. Bei einem geöffneten Container gehört das ausführende System zur Vertrauensbasis. Dateigröße, Zeitstempel und andere äußere Metadaten können je nach Format sichtbar sein.

## 2. Wählbare Schutzstufen

| Schutzstufe | Pflicht beim Öffnen | Einsatz und Folgen |
| --- | --- | --- |
| Passwort oder Passphrase | Das gewählte Geheimnis des Containers. | Auf unterstützten Geräten ohne registrierte Hardware verwendbar. Bei einer gestohlenen Kopie hängt der Schutz wesentlich von der Stärke des Geheimnisses und der passwortbasierten Schlüsselableitung ab. |
| Hardwaregebunden | Container-Passphrase und registrierter Hardware-Authentikator. | Geeignet, wenn der Nutzer einen Besitzfaktor will oder Biometrie aus Gründen der Zugänglichkeit oder Verfügbarkeit ausschließt. |
| Hardwaregebunden mit Biometrie | Container-Passphrase, registrierter Hardware-Authentikator und frische Iris- oder Gesichtsprüfung über ein zugelassenes Verfahren. | Wird Biometrie bei der Einrichtung gewählt, ist sie für den betreffenden Container verbindlich. |
| Red Box | Container-Passphrase, registrierter **externer** Hardware-Authentikator und frische Iris- oder Gesichtsprüfung mit den Pflichtprüfungen in Abschnitt 4. | Höchste Schutzstufe. Ihre Verfügbarkeit hängt von der Abnahme der konkreten Hardware- und Plattformkombination ab. |

**Verschachtelung** ist zusätzlich wählbar. Der erste Umfang sieht einen äußeren Container mit einem oder mehreren nebeneinanderliegenden inneren Containern vor. Jede Ebene hat einen unabhängigen Datenschlüssel und eine eigene Freigaberegel. Der innere Container bleibt nach dem Öffnen des äußeren gesperrt. Verwenden beide Ebenen eine Passphrase, müssen sie verschieden sein. Eine innere Red Box erfüllt ihre eigenen drei Faktorprüfungen. Mehrere Passphrasen zählen weiterhin zur selben Faktorart Wissen.

## 3. Gemeinsame Anforderungen

| ID | Anforderung |
| --- | --- |
| FE-01 | Vor dem Verschlüsseln zeigt Fully-Encrypted die benötigten Faktoren, die Geräteabhängigkeit und die Folgen eines Verlusts. Die Auswahl wird ausdrücklich bestätigt. |
| FE-02 | Geschützte Daten werden authentifiziert verschlüsselt. Schlüsselableitung und Verschlüsselung verwenden etablierte Verfahren aus gepflegten Bibliotheken. Für die passwortbasierte Schlüsselableitung ist Argon2id nach RFC 9106 ein Kandidat. Format, Parameter und Bibliotheken werden im Architekturentwurf festgelegt. |
| FE-03 | Ist Biometrie vorgeschrieben, wird die Container-Passphrase bei jedem Entsperren zusätzlich eingegeben. Die Regel gilt auch bei einem Wechsel von Iris zur Gesichtserkennung und bei der Wiederherstellung. Eine Systemanmeldung oder Geräte-PIN kann die Container-Passphrase nicht ersetzen. |
| FE-04 | Die gewählte Freigaberegel ist kryptografisch an Container, Schlüsselmaterial und Formatversion gebunden. Manipulierte oder nicht unterstützte Freigaberegeln führen zur Sperre. Jeder tatsächlich vorhandene Weg zum Datenschlüssel muss die gewählte Regel erfüllen. |
| FE-05 | Das Ändern der Schutzstufe oder der zugelassenen Faktoren verlangt die vollständige Freigabe nach der bisherigen Regel. Eine sicherheitsrelevante Migration, bei der ein früherer Freigabeweg den vorhandenen Datenschlüssel weiterhin erschließen könnte, muss einen neuen unabhängigen Datenschlüssel verwenden und die Daten konsistent neu verschlüsseln. Frühere Kopien und Sicherungen unterliegen ihrer damaligen Freigaberegel und sind bei Bedarf gesondert zu migrieren. |

## 4. Pflichtprüfungen der Red Box

Alle folgenden Anforderungen sind verbindlich. Die drei Faktoren werden für denselben Container und denselben aktuellen Entsperrvorgang geprüft.

| ID | Pflichtprüfung | Freigabebedingung |
| --- | --- | --- |
| RB-01 | Wissen | Die Container-Passphrase wird für den aktuellen Vorgang eingegeben und ist für die Freigabe des Datenschlüssels erforderlich. |
| RB-02 | Besitz und Freigabeabsicht | Ein registrierter externer Hardware-Authentikator verwendet dafür einen nicht exportierbaren Schlüssel. Der Nutzer bestätigt den konkreten Vorgang aktiv am Authentikator. Eine bloße Geräteverbindung reicht nicht aus. |
| RB-03 | Biometrie | Iris oder Gesicht wird frisch über ein registriertes, auf der Plattform abgenommenes Verfahren geprüft. Erforderlich sind die Übereinstimmung mit einem zugelassenen biometrischen Merkmal und eine bestandene Prüfung gegen Präsentationsangriffe (PAD), einschließlich Lebenderkennung. Änderungen der registrierten Identität erfordern die bisherige vollständige Freigabe. |
| RB-04 | Vertrauenswürdige Erfassung | Die Komponente für die Schlüsselfreigabe muss Herkunft, Integrität und Aktualität des biometrischen Ergebnisses prüfen können. Die Plattform muss die tatsächlich verwendete biometrische Methode verlässlich durchsetzen oder nachweisen. Ein allgemeines Signal wie WebAuthn User Verification reicht dafür nicht aus, da auch eine PIN diese Prüfung erfüllen kann. Eine Webcam ist zulässig, sobald ihre konkrete Kombination aus Sensor, Software und Plattform abgenommen ist. |
| RB-05 | Bindung an den Entsperrvorgang | Hardware- und Biometrienachweis gelten jeweils für genau einen Vorgang am vorgesehenen Container. Wiederholte, abgelaufene, fremde oder aus einer anderen Sitzung übernommene Nachweise führen zur Sperre. |
| RB-06 | Gemeinsame Schlüsselfreigabe | Ein geschützter Mechanismus gibt das erforderliche Schlüsselmaterial erst nach erfolgreicher Prüfung aller drei Faktoren frei. Das gilt auch mit einer kopierten Datei außerhalb der normalen Oberfläche und bei jeder Sicherung. Ein Token, der nur einen Anmeldenachweis liefert, oder eine Anwendung, die nur ein lokales Prüfergebnis abfragt, genügt allein für diesen Nachweis nicht. |
| RB-07 | Verhalten bei Fehlern | Fehlende Faktoren, unklare Ergebnisse, nicht zugelassene Sensoren oder fehlgeschlagene Integritätsprüfungen lassen den Container gesperrt. Fehlversuche werden von der zuständigen geschützten Komponente begrenzt. Nach dem Sperren verlangt jedes erneute Öffnen einen neuen Freigabevorgang. |
| RB-08 | Biometrische Daten | Der Abgleich erfolgt lokal in einer geschützten Komponente. Rohbilder und biometrische Vorlagen gehören weder in den Container noch in Sicherungen oder Protokolle von Fully-Encrypted. Der Anwendung steht nur der für die Freigabe erforderliche Nachweis zur Verfügung. |

## 5. Ausfall und Ersatz

Bei der Einrichtung kann der Nutzer einen Ersatz-Authentikator und ein zweites zugelassenes biometrisches Verfahren registrieren. Die App muss vor Abschluss anbieten, den Ersatz unter der vollständigen Red-Box-Regel zu prüfen. Beim Öffnen genügt jeweils ein registrierter Hardware-Authentikator und ein registriertes biometrisches Verfahren, immer zusammen mit der Container-Passphrase. Ein späterer Austausch setzt die bisherige vollständige Freigabe voraus.

Geht die Passphrase verloren oder ist eine der drei Faktorarten dauerhaft nicht mehr verfügbar, bleibt der Inhalt gesperrt. Das gilt auch beim Einspielen einer Sicherung. Ersatzgeräte erhöhen die Verfügbarkeit. Die Sicherung enthält nur verschlüsselte Daten und unterliegt der für diese Version geltenden Freigaberegel.

## 6. Abnahme vor Freigabe der Red Box

| ID | Prüfung | Erwartetes Ergebnis |
| --- | --- | --- |
| AC-01 | Richtige Passphrase, registrierter Schlüssel und frische zulässige Biometrie. | Der vorgesehene Container öffnet sich. Ein registrierter Ersatzweg besteht dieselbe Prüfung. |
| AC-02 | Jeweils ein Faktor fehlt oder ist falsch. Zur Prüfung gehören ein fremder Hardware-Schlüssel und eine Plattformbestätigung allein per PIN. | Der Container bleibt gesperrt. |
| AC-03 | Vorgelegtes Papierfoto, Bildschirmfoto oder abgespieltes Video bei Gesichtsprüfung. Bei Iris die für das zugelassene System relevanten Prüfvorlagen. | Die Freigabe wird verweigert. |
| AC-04 | Unzulässiger Sensor, nicht vertrauenswürdige Bildquelle oder nicht zum Vorgang gehörender Nachweis. | Die Freigabe wird verweigert. |
| AC-05 | Containerkopie und wiederhergestellte Sicherung, jeweils mit vollständigen Faktoren und mit jeweils einem ausgelassenen Faktor. | Zugriff nur mit der vollständigen Regel der jeweiligen Version, auch außerhalb der vorgesehenen Oberfläche. |
| AC-06 | Veränderte Daten oder Freigabemetadaten, Ausfall der Kamera, abgebrochene Freigabe und Versuch einer Regeländerung ohne vollständige bisherige Freigabe. | Der Container bleibt gesperrt oder die Änderung wird verworfen. |
| AC-07 | Äußeren Container öffnen und auf einen gesperrten inneren Container zugreifen. | Der innere Container verlangt weiterhin seine eigene vollständige Freigabe. |
| AC-08 | Wechsel der Schutzstufe oder Austausch eines Authentikators mit einer alten Sicherung und einer unterbrochenen Migration. | Die neue Version folgt der neuen Regel. Die alte Version folgt ihrer bisherigen Regel. Ein Abbruch hinterlässt eine konsistent wiederherstellbare Version. |

Einzelne Foto- und Videotests sind Mindestprüfungen. Vor Freigabe sind für jede unterstützte Kombination die Fehlakzeptanz, Fehlzurückweisung und Wirksamkeit der PAD anhand eines vorher festgelegten Prüfplans zu bewerten. Sensor, Softwareversion, Plattform, Prüfumfang und Ergebnisse müssen dokumentiert sein. Offen sind die konkrete Hardwareauswahl, die geschützte Schlüsselfreigabe, die Grenzwerte und das Containerformat. Die Red Box erhält erst nach erfolgreichem Nachweis der Anforderungen einen Freigabestatus.

## Quellen

- [Fully-Encrypted – Encryption Software Reference Study](https://github.com/Robin-Goerlach/Fully-Encrypted/blob/32609d9d0e65e9518a0eb0f37756f8d78cd12496/docs/en/ENCRYPTION-SOFTWARE-REFERENCE.md), insbesondere die Abschnitte zu Bedrohungsmodell, Wiederherstellung und alternativen Schlüsselfreigaben.
- [NIST SP 800-63B-4 – Use of Biometrics](https://pages.nist.gov/800-63-4/sp800-63b.html#biometrics), Orientierung für biometrische Prüfqualität, PAD und Authentikatoren. NIST behandelt Netzwerkauthentifizierung und verlangt dort eine nichtbiometrische Alternative. Die Red Box definiert eine lokale Containerregel mit verpflichtender Biometrie und beansprucht keine NIST-AAL-Einstufung.
- [W3C Web Authentication Level 3 – Authentication Factor Capability](https://www.w3.org/TR/webauthn-3/#sctn-authentication-factor-capability), zu den unterschiedlichen Bedeutungen von User Verification.
- [RFC 9106 – Argon2 Memory-Hard Function](https://www.rfc-editor.org/rfc/rfc9106.html), Referenz für den Kandidaten zur passwortbasierten Schlüsselableitung.
