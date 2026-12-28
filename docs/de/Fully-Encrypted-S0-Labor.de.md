# Fully-Encrypted – S0-Laborbefund und nächster S1-Schnitt

**28. Dezember 2026 · S0 BLOCKIERT (Preflight durchgeführt) · keine Verschlüsselungsabnahme**

[English](../en/Fully-Encrypted-S0-Lab.en.md) · [Roadmap](./Fully-Encrypted-Software-Roadmap.de.md) · [Backendentscheidung](./Fully-Encrypted-Software-Backend.de.md)

## 1. Tatsächlich beobachtet (S0-PRE-01)

| Prüfung | Ist-Ergebnis der aktuellen Ausführungsumgebung |
| --- | --- |
| OS | Debian GNU/Linux 13 (trixie), 13.7; x86_64 |
| Kernel | 6.18.64 |
| Identität/Rechte | uid=1000 (agent); CapEff=0000000000000000, CapBnd=0000000000000000; sudo nicht verfügbar |
| Programme | cryptsetup, veracrypt, dmsetup und mkfs.ext4 nicht im PATH; dpkg-query findet cryptsetup-bin/libcryptsetup12/e2fsprogs nicht |
| Loop/Mapper | losetup vorhanden; /dev/mapper/control, /dev/loop-control und /dev/loop0 nicht vorhanden |
| Mount-Tools | mount, umount, findmnt vorhanden; ext4 in /proc/filesystems gelistet |
| Schluss | Die für eine echte Kernel-Zuordnung, Dateisystemformatierung und Mount benötigten Programme, Geräteknoten und Privilegien fehlen. Preflight kann keine erfolgreiche Verschlüsselung, kein korrektes Unmount oder Restore belegen. |

Ausgeführt wurden rein lesende Umgebungsprüfungen (`cat /etc/os-release`, `uname`, `id`, `command -v`, `dpkg-query -W`, `ls`, `grep ^Cap /proc/self/status`, `/proc/filesystems`). Kein Paket installiert, keine privilegierte Operation versucht, keine Datei formatiert, kein Mapping und kein Mount erzeugt. Kein S0-Funktionstest und keine Simulation. Exakte Backend-Version: nicht verfügbar. Debian-Paketstand im Web separat beschrieben (ADR-SW-001); dies ersetzt keine installierte Versionsprüfung.

| Test-ID | Teilnachweis | Status |
| --- | --- | --- |
| S0-PRE-01 | Umgebung/Abhängigkeiten geprüft | durchgeführt; Voraussetzungen nicht erfüllt |
| S0-LAB-01 | Anlage, Format, Mapping, Mount, Datei-I/O und Schließen | blockiert / nicht ausgeführt |
| S0-LAB-02 | Wiederöffnung, falscher Zugang, kein fremder Zustand | blockiert / nicht ausgeführt |
| S0-LAB-03 | Unveränderlicher Nur-Lesen-Lauf | blockiert / nicht ausgeführt |
| S0-LAB-04 | Geschlossene Kopie unabhängig öffnen | blockiert / nicht ausgeführt |
| S0-LAB-05 | Unterbrechung, belegter Mount, Ablehnung unbekannter Daten | blockiert / nicht ausgeführt |
| S0-INT-01 | Authentifizierter Modus, Daten-/Metadatenintegrität | offen; separat, kein S0-Baseline-Ersatz |

## 2. Voraussetzung für den realen Nachweis

Empfehlung: kleine Debian-13-amd64-VM auf dem SASD-R&D-KVM-Host (z.B. 2 vCPU/4 GB RAM, 16–20 GB virtuelle Disk, mindestens 2 GiB freier tatsächlich verfügbarer Platz; begründete Richtwerte, keine verbindliche Hardwarevorgabe). Nur entbehrliche VM ohne reale durchgereichte Datenträger, produktive Mounts, gemeinsame Host-Ordner, USB-Passthrough oder sensible Daten. Snapshot vor Tests. Offline-Lauf nach Installation der Distributionspakete `cryptsetup-bin`, `dmsetup`, `util-linux`, `mount`, `e2fsprogs`, `coreutils` (als VM-Administrator; `sudo` nur falls eingerichtet). Kernel-Loop/dm_crypt/ext4, gültige Geräteknoten, ausreichend Platz und Entropie. Keine globale Rechteänderung oder privilegierter Container auf dem Produktivhost. Vor Start Netzadapter der VM entfernen/trennen; keine Swap-/Hibernation-/Crashdump-Ausleitung oder Terminalaufzeichnung. Versionen und VM-Snapshot-ID dokumentieren.

**Anweisungen hier sind ein noch nicht ausgeführtes, manuell zu prüfendes Laborprotokoll, kein Skript zum blinden Einfügen.** Jede Befehlsgruppe einzeln lesen, erwartete Identitäten und Rückgabewerte bestätigen; bei Abweichung sofort stoppen. Insbesondere niemals `/dev/sd*`, `/dev/nvme*` oder einen bestehenden Mapper formatieren. Bei Unterbrechung keine globale Cleanup-Aktion; VM bei unklarer Zuordnung isoliert lassen und auf Snapshot zurückgehen. Kein echtes Nutzerpasswort eingeben. Keine Geheimnisse, Volume Keys, `--dump-volume-key`, Debug-Logs oder Shell-Tracing. Eine nur für den Test gewählte andere Passphrase interaktiv ohne Echo eingeben; nicht in Befehle/Historie/Protokoll.

## 3. Laborablauf (S0-LAB-01 bis 05, noch nicht durchgeführt)

### A. Preflight und private Wegwerfdatei

Als VM-Administrator nach Paketinstallation die folgenden Versionen/Rechte prüfen. Bei fehlender Software/Geräteknoten oder nicht verfügbarer Kernelunterstützung stoppen.

```bash
# Record versions / Voraussetzungen protokollieren (no secrets).
cat /etc/os-release
uname -r
id
cryptsetup --version
losetup --version
mount --version
mkfs.ext4 -V
test -c /dev/mapper/control
test -c /dev/loop-control
```

Alle weiteren Gruppen in derselben VM-Adminsitzung, privates Verzeichnis, neu entstandene Datei und eindeutiger Mappingname. `findmnt`/ `cryptsetup status` dürfen vor Anlage keinen aktiven Mount/Mapper melden (Nicht-Null erwartet); Ausgabe und Identität prüfen. Bei Namenskollision neuen Lauf erstellen. `fallocate` reserviert auf vielen FS Speicher, thin provisioned VM/Host kann dennoch voll werden.

```bash
# In disposable VM only; run as VM administrator with tracing disabled.
set +x
umask 077
work=$(mktemp -d /var/tmp/fe-s0.XXXXXXXX) || exit 1
image="$work/lab.luks2"
mnt="$work/mnt"
name="fe-s0-${work##*.}"
mkdir -m 700 -- "$mnt" || exit 1
( set -o noclobber; : > "$image" ) || exit 1
fallocate -l 256M -- "$image" || exit 1
# Inspect file identity and available space before proceeding.
stat -c '%F %d:%i links=%h size=%s %n' -- "$image"
df -h -- "$work"
( test -f "$image" && test ! -L "$image" && test "$(stat -c %h -- "$image")" = 1 ) || exit 1
# Both commands below must report no existing association/mount.
losetup -j "$image"
findmnt --mountpoint "$mnt"
( test ! -e "/dev/mapper/$name" && test ! -L "/dev/mapper/$name" ) || exit 1
cryptsetup status "$name"
```


### B. Nur den überprüften Loop zuordnen und formatieren

**S0-Baseline ist absichtlich nicht authentifiziert:** Plain AES-XTS als Vergleich, Argon2id für den Test-Keyslot; keine dauerhafte Parameterentscheidung. Prüfen, dass der von losetup ausgegebene Blockdevice-Pfad exakt zur eigenen frisch angelegten Datei gehört (Major:Minor und Backing File, keine fremde Zuordnung), vor Formatierung erneut prüfen. Kein `--batch-mode`. Nur einen Slot, keine Tokens. Testpassphrase am TTY zweimal eingeben. Bei Fehler nicht erneut formatieren, sondern Zustand ermitteln.

```bash
# Stop unless image is the fresh regular file and mapping name/mountpoint are free.
loop=$(losetup --find --show -- "$image") || exit 1
losetup --list --noheadings --output NAME,BACK-FILE,RO "$loop"
# Confirm exact backing file and that no other process/operation owns it.
test "$(losetup --list --noheadings --raw --output BACK-FILE "$loop")" = "$image" || exit 1
cryptsetup luksFormat --type luks2 --cipher aes-xts-plain64 --key-size 512 --pbkdf argon2id "$loop" || exit 1
# Confirm success, then inspect non-secret type/slots/parameters:
cryptsetup luksDump "$loop" || exit 1
cryptsetup open --type luks2 --tries 1 "$loop" "$name" || exit 1
cryptsetup status "$name"
lsblk -o NAME,TYPE,MAJ:MIN,RO,FSTYPE "$loop"
```

Ein Erfolg von open allein ist noch kein Dateisystem. Prüfe Status, Mapper/Loop, LUKS2, erwarteten UUID/KDF/Cipher, keine Tokens, einen aktiven Slot. Erst dann das neu entstandene Mapper-Gerät mit ext4 formatieren, einhängen und synthetische Daten erzeugen.

```bash
# Only after checking the exact newly acquired mapper -> loop -> image chain.
test "$(losetup --list --noheadings --raw --output BACK-FILE "$loop")" = "$image" || exit 1
test -b "/dev/mapper/$name" || exit 1
# Recheck mapper chain via cryptsetup status and lsblk immediately before mkfs.
mkfs.ext4 "/dev/mapper/$name" || exit 1
mount -t ext4 -o nodev,nosuid,noexec "/dev/mapper/$name" "$mnt" || exit 1
findmnt --mountpoint "$mnt" -o SOURCE,TARGET,FSTYPE,OPTIONS || exit 1
# Synthetic payload only / ausschließlich synthetische Testdaten.
printf '%s\n' 'Fully-Encrypted S0 synthetic fixture v1' > "$mnt/fixture.txt"
mkdir -- "$mnt/sub"
dd if=/dev/zero of="$mnt/sub/zeros.bin" bs=1024 count=64 status=none
(cd "$mnt" && sha256sum fixture.txt sub/zeros.bin) > "$work/expected.sha256"
sync
```

Verifizieren: Dateihashes, Mountoptionen, tatsächlicher Mapper. Verzeichnis verlassen, keine Prozesse im Mount. Normales Schließen, alle drei Ebenen unabhängig prüfen. Wenn unmount scheitert, Mapping stehen lassen; Fehler und verbleibenden Zustand protokollieren. Kein force/lazy.

```bash
# Check actual source/identity before each cleanup; stop on first failure.
umount -- "$mnt" || exit 1
cryptsetup close "$name" || exit 1
# Verify mount absent and mapper inactive before detaching the exact owned loop.
findmnt --mountpoint "$mnt"
cryptsetup status "$name"
losetup -j "$image"
# Only if loop still exists AND the backing file is still the exact own image:
test "$(losetup --list --noheadings --raw --output BACK-FILE "$loop")" = "$image" || exit 1
losetup -d "$loop" || exit 1
# Verify no remaining association; autoclear can be delayed.
losetup -j "$image"
```

Wenn die Loop-Zuordnung bereits automatisch verschwunden ist, detach überspringen; bei verbleibender fremder oder mehrdeutiger Zuordnung nicht anfassen. Erst nach leerer eigener Zuordnung gilt closed.

### C. Falsche Passphrase, Wiederöffnung und RO

Auf der geschlossen verifizierten Testdatei einen neuen eigenen Loop (wie B, vorzugsweise RO) zuordnen. `cryptsetup open --type luks2 --readonly --tries 1 "$loop" "$name"` mit falscher synthetischer Passphrase. Erwartet: Nicht-Null; kein aktiver Mapper/Mount; ausschließlich eigenen Loop nach Prüfung lösen. Containerhash vorher/nachher gleich. Danach mit richtiger Passphrase ein echter RO-Lauf. ext4 nur nach sauberem Ende B; RO allein reicht wegen Journalreplay nicht. Bei dirty FS keine implizite Reparatur, keine RW-Umstellung.

```bash
sha256sum -- "$image" > "$work/closed-image.sha256"
loop=$(losetup --find --show --read-only -- "$image") || exit 1
losetup --list --noheadings --output NAME,BACK-FILE,RO "$loop"
cryptsetup open --type luks2 --readonly --tries 1 "$loop" "$name" || exit 1
cryptsetup status "$name"
lsblk -o NAME,TYPE,RO,FSTYPE "$loop"
mount -t ext4 -o ro,noload,nodev,nosuid,noexec "/dev/mapper/$name" "$mnt" || exit 1
findmnt --mountpoint "$mnt" -o SOURCE,TARGET,FSTYPE,OPTIONS || exit 1
(cd "$mnt" && sha256sum -c "$work/expected.sha256")
touch "$mnt/must-not-exist"
# Expected touch failure; close using the checked procedure above.
# Only after confirmed complete close:
sha256sum -c "$work/closed-image.sha256"
```

`touch` muss scheitern, danach keine Datei dieses Namens. Für RO denselben geprüften Schließablauf B anwenden. Imagehash muss exakt übereinstimmen, alle synthetischen Datei-Hashes korrekt. Ein Dateihash ist ein Laborvergleich mit bekannter Erwartung, kein kryptografisches Authentizitätsmerkmal des Formats.

### D. Unabhängige vollständige Kopie

Geschlossenen Container auf demselben Referenzsystem in eine separate neue Datei kopieren. Prüfen, dass Inodes unterschiedlich sind; keine Hardlinks. Keine reine Headerkopie. Dann Kopie nach C öffnen (eigener neuer Mappingname und neuer Loop, neuer leerer privater Mountpunkt, dieselben RO-Schutzmaßnahmen), Hashes der Nutzdaten vergleichen, sauber schließen. Original bleibt währenddessen geschlossen; Original- und Kopiehash danach unverändert.

```bash
# Original closed, no mapper/loop/mount, no concurrent writers.
copy="$work/restore.luks2"
# Must not exist (including symlink); destination is inside our private directory.
( test ! -e "$copy" && test ! -L "$copy" ) || exit 1
cp --no-clobber --reflink=never -- "$image" "$copy" || exit 1
cmp -- "$image" "$copy" || exit 1
stat -c '%d:%i %h %n' -- "$image" "$copy"
# Use a NEW mapping name and mountpoint; in that separate run set image="$copy".
# Repeat RO and verified close (against original fixture manifest).
```


### E. Fehlerfälle (separate Läufe mit neuen Wegwerfdateien)

- Mount belegt: in einer zweiten VM-Shell das eigene Mountverzeichnis als cwd halten. Normales umount muss scheitern und Mapping bestehen bleiben; Shell verlässt cwd, danach normal schließen.
- Abbruch: nach Loop-Anlage, nach Mapping und nach Mount je Lauf stoppen; tatsächliche eigene Ressourcen protokollieren und nach eindeutiger Identitätsprüfung rückwärts abbauen. Abbruch während Backendoperation mit VM-Snapshot und neuer Testdatei; image nicht automatisch reparieren. Bei SIGKILL/Reboot Zustand erneut ermitteln, nicht auf Shellvariablen vertrauen.
- Neue leere/abgeschnittene Testkopie im RO-Loop mit explizitem `--type luks2` ablehnen; nichts formatieren/reparieren, Hash gleich. Eine Kopie mit nur einer defekten redundanten Headerregion gesondert untersuchen: automatische Wiederherstellung ist möglich und muss für S1 kontrolliert werden. Niemals auf Original manipulieren.
- Zweiter Öffnungsversuch desselben Images ist für S1 ein eigener Negativtest; native Backend-Tools nicht als Gewähr für anwendungsweite Exklusivität bewerten. Kein experimentelles mehrfaches RW-Mount desselben Dateisystems.
- Nach jedem Lauf `findmnt`, `cryptsetup status` und `losetup -j` für genau die eigenen Objekte; Originalvolume/VM-Systemvolume unberührt lassen. Nach vollständigem Ende synthetische lokale Testartefakte entfernen bzw. VM zurücksetzen. Kein `losetup -D`, kein pauschales Schließen/Aushängen, kein blindes `rm -rf`.

S0-LAB-01–04 mindestens zweimal mit frischen Dateien, einmal nach VM-Neustart (Original geschlossen), offline durchführen. S0-LAB-05 dokumentieren; alle Fehlerfälle vor S1-Abnahme erweitern. Testdatenhashes vergleichen, keine Freigabe aus einem erfolgreichen Kommando allein ableiten. S0-INT-01 erst separat nach ADR-SW-001: authentifizierten Modus qualifizieren und Manipulation, Crash, RO, Wiederherstellung sowie Rollbackgrenzen auf separaten Kopien testen.

## 4. Ergebnisprotokoll (pro Lauf ausfüllen)

| Feld | Inhalt |
| --- | --- |
| Run-ID, Datum, Test-ID | noch offen |
| VM OS, Kernel, cryptsetup, util-linux, ext4-Tools, Snapshot, Offline-Nachweis | noch offen |
| Imagepfad/Dateiidentität/Größe, Mappingname, Loop/Mapper-Major:Minor, Mountpfad | noch offen |
| Format/Cipher/KDF/Slots/Tokens, Kerneloptionen | noch offen; keine geheimen Daten/Schlüssel |
| Synthetische Eingaben, erwartetes Verhalten | siehe Testschritte; nie Passphrase protokollieren |
| Tatsächliches Verhalten, Exitcodes | nicht durchgeführt |
| Vor-/Nach-Hashes, State-Checks, beobachtete Fehler | nicht durchgeführt |
| Bewertung, Einschränkungen, Restaufgaben | blockiert bis VM vorhanden |

## 5. Kleinster S1-Schnitt nach S0 (noch nicht implementiert)

**S1-A – neue geschlossene Labordatei erstellen.** Normaler Einstiegspunkt (vorgeschlagen): `fully-encrypted create --lab --size-mib 256 ./example.luks2`. Kennzeichnung TEST ONLY. Die Ausgabe enthält Pfad und verifizierten Zustand, nie Geheimnisse. Der Befehl erzeugt ausschließlich eine neue reguläre Datei, fragt eine Passphrase interaktiv zweimal, erstellt den Backendheader und das leere ext4 auf dem eigenen Mapping, prüft den Abschluss und schließt vollständig; kein persistenter Mount. Keine eigene Formatdefinition; der konkrete Formatmodus bleibt bis Integritätsentscheidung für Produkte offen. Für S1-A zunächst nur dann Implementierungsfreigabe, wenn S0-LAB-01..04 erfolgreich und Gate/Scope geklärt sind; die Laborausgabe bleibt entbehrlich. Noch kein Passwortwechsel, Import, GUI, Wiederherstellungsschalter, Geräteoperationen oder Backend-Plugin.

Komponenten:
1. CLI/Argument- und Größenvalidierung, FE-01-Freigabe/Verlustwarnung, TTY bzw. Backenddialog und stabile Exitcodes.
2. Create-Anwendungsfall mit exklusiver Neuanlage, kurzer Identitäts-/Ownership-Transaktion, Zustandsprüfung vor/nach jeder Operation.
3. Schmaler cryptsetup-Adapter und eigener OS-Adapter für Loop/Mappings/Dateisystem/Mountstatus, feste argv und Rechteprüfung, kein Shellstring.
4. Testpaket: Unit-Tests für Eingabe-/Pfadvalidierung, Argumentlisten/Fehlerpfade und Zustandsübergänge; VM-Integration zusätzlich echte Formatierung, korrekte/falsche Passphrase und Prüfung auf keine Restzuordnungen. Abbruch vor/nach jedem Schritt, Konflikt, Platzmangel, vorhandene Datei (Hash unverändert), Tokenfreiheit, TTY-Abbruch, synthetischer Geheimnis-Sentinel (SW-01, SW-03, SW-04, SW-06, SW-08, SW-10). Kein produktiver Einsatz.

Danach **S1-B** erst open/status/close (inkl. RO und belegtem Mount), danach **S1-C** geschlossene Sicherung / Wiederherstellung. Jedes Paket separat real abnehmen; SW-01..12 vollständig vor Release. Keine Gerüste für fernere Stufen.

**Nächster konkreter Schritt:** Debian-13-Labor-VM bereitstellen und S0-LAB-01..04 dort ausführen. Bis dahin S0 blockiert, S1-A geplant. Strategie erhält ausschließlich Befund ADR-SW-001 zur Integrität und keine neue Hardwareanforderung.
