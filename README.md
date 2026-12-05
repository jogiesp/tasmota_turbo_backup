Tasmota Turbo Backup ⚡

"Tasmota" (https://img.shields.io/badge/Tasmota-Backup-blue?style=flat-square)
"decode-config" (https://img.shields.io/badge/decode--config-v16.0.0.0-brightgreen?style=flat-square)

Schnelle, saubere und zuverlässige Backups deiner Tasmota-Geräte im Netzwerk – mit Turbo-Speed, übersichtlichen Dateinamen und automatischer Prüfung! 🚀

---

Inhaltsverzeichnis

- "Ziel" (#ziel)
- "Funktionen" (#funktionen)
- "Voraussetzungen" (#voraussetzungen)
- "Installation von decode-config und virtueller Umgebung" (#installation-von-decode-config-und-virtueller-umgebung)
- "Installation von nmap" (#installation-von-nmap)
- "Tasmota Turbo Backup Script installieren" (#tasmota-turbo-backup-script-installieren)
- "Netzwerk anpassen" (#netzwerk-anpassen)
- "Backup starten" (#backup-starten)
- "Decoder aktualisieren" (#decoder-aktualisieren)
- "Mehrere Linux-Benutzer verwenden" (#mehrere-linux-benutzer-verwenden)
- "Hinweise und Fehlerbehandlung" (#hinweise-und-fehlerbehandlung)
- "Nutzung ohne virtuelle Umgebung" (#nutzung-ohne-virtuelle-umgebung)
- "Lizenz" (#lizenz)
- "Mitwirken und Special Thanks" (#mitwirken-und-special-thanks)

---

Ziel

Dieses Projekt sichert automatisch Tasmota-Geräte im lokalen Netzwerk.

Die Backups werden in einem übersichtlichen Format gespeichert:

tasmota-HOSTNAME-BOARDID-FIRMWARE-YYYYMMDD.dmp

Dadurch sind die Dateien eindeutig zuzuordnen und chronologisch sortierbar.

Funktionen

- 🔍 Automatische Suche nach Geräten mit offenem Port 80
- ⚡ Parallele Backups für höhere Geschwindigkeit
- 🧭 Automatischer Ausschluss der Router-IP
- ⏱️ Zeitlimit pro Gerät, damit einzelne Geräte den gesamten Vorgang nicht aufhalten
- 📦 Speicherung im originalen DMP-Format
- ✅ Automatische Prüfung der erstellten Backups durch einen zusätzlichen Decode-Test
- 📋 Übersichtliche Zusammenfassung am Ende
- ℹ️ Nicht kompatible Geräte werden als übersprungen angezeigt
- 🛡️ Alte Backups bleiben erhalten
- 🚫 Kein automatisches Löschen vorhandener Backups

Aktuelle Einstellungen des Turbo-Skripts

Einstellung| Wert
Parallele Backups| 4
Timeout pro Gerät| 20 Sekunden
Scan| nmap, Port 80
Backup-Format| DMP
Backup-Prüfung| Decode-Test nach JSON
Automatisches Löschen| Deaktiviert

HTTP-Fehler 404 und 418 werden als übersprungene Geräte behandelt. Das ist nicht automatisch ein echter Backup-Fehler: Nicht jedes Gerät mit offenem Port 80 ist ein Tasmota-Gerät.

---

Voraussetzungen

1. Linux / Raspberry Pi OS, Debian oder Ubuntu
2. Python 3.8 oder neuer
3. Git
4. nmap
5. Tasmota-Geräte im Netzwerk
6. "decode-config" (https://github.com/tasmota/decode-config)

Installation von decode-config und virtueller Umgebung

1. Repository klonen

git clone https://github.com/tasmota/decode-config.git ~/decode-config

2. In das Verzeichnis wechseln

cd ~/decode-config

3. Python und benötigte Pakete installieren

sudo apt update
sudo apt install -y python3 python3-venv python3-pip git

4. Virtuelle Umgebung erstellen

python3 -m venv venv

5. Abhängigkeiten installieren

./venv/bin/python -m pip install --upgrade pip

./venv/bin/python -m pip install -r requirements.txt

6. Auf die aktuelle Decoder-Version wechseln

Die aktuell verwendete Version ist v16.0.0.0.

git fetch --tags origin

git switch --detach v16.0.0

7. Version überprüfen

./venv/bin/python decode-config.py --version

Erwartete Ausgabe:

decode-config.py v16.0.0.0

Damit ist der Decoder einsatzbereit. 🎉

---

Installation von nmap

sudo apt update

sudo apt install -y nmap

Überprüfen:

nmap --version

---

Tasmota Turbo Backup Script installieren

Das Turbo-Backup-Skript wird direkt aus GitHub heruntergeladen.

cd ~/decode-config

wget https://raw.githubusercontent.com/jogiesp/tasmota_turbo_backup/main/tasmota_turbo_backup.sh -O tasmota_turbo_backup.sh

Skript ausführbar machen:

chmod +x tasmota_turbo_backup.sh

Das Skript verwendet die virtuelle Python-Umgebung unter "~/decode-config/venv".

---

Netzwerk anpassen

Die Netzwerkeinstellungen werden direkt im Skript vorgenommen.

Beispiel:

SUBNET="192.168.178.0/24"
ROUTER_IP="192.168.178.1"

Passe diese Werte an dein eigenes Netzwerk an.

Weitere Einstellungen:

- "CONCURRENCY": Anzahl paralleler Backups
- "PER_HOST_TIMEOUT": Zeitlimit pro Gerät

---

Backup starten

In das Projektverzeichnis wechseln:

cd ~/decode-config

Backup starten:

./tasmota_turbo_backup.sh

Eine Aktivierung der virtuellen Umgebung ist nicht notwendig, wenn das Skript den Python-Interpreter direkt über "./venv/bin/python" aufruft.

Backup-Verzeichnis kontrollieren

ls -lh ~/decode-config/tasmota/

Beispiel für einen Dateinamen:

tasmota-Kaffee-0438-Kaffee-15.1.0_20251024.dmp

Was passiert beim Backup?

1. Das Netzwerk wird nach möglichen Geräten mit offenem Port 80 durchsucht.
2. Die Router-IP wird ausgeschlossen.
3. Die gefundenen Geräte werden parallel überprüft.
4. Kompatible Tasmota-Geräte werden gesichert.
5. Jede erstellte DMP-Datei wird zusätzlich mit decode-config überprüft.
6. Nur erfolgreich geprüfte Backups werden in den Backup-Ordner übernommen.
7. Am Ende erscheint eine Zusammenfassung mit erfolgreichen Backups, übersprungenen Geräten und echten Fehlern.

Wichtig: Vorhandene Backups werden nicht automatisch gelöscht oder überschrieben. Ältere Sicherungen bleiben erhalten.

---

Decoder aktualisieren

Wenn eine neue Version von decode-config verfügbar ist, kann der Decoder aktualisiert werden.

Zunächst in das Verzeichnis wechseln:

cd ~/decode-config

Neue Tags herunterladen:

git fetch --tags origin

Auf die gewünschte Version wechseln, beispielsweise:

git switch --detach v16.0.0

Abhängigkeiten aktualisieren:

./venv/bin/python -m pip install -r requirements.txt

Version kontrollieren:

./venv/bin/python decode-config.py --version

Wichtiger Hinweis zu eigenen Skripten

Im Projektverzeichnis können eigene Skripte liegen, die nicht zum offiziellen decode-config-Repository gehören.

Beispiele:

- "tasmota_turbo_backup.sh"
- "tasmota_auto.sh"
- "tasmota_cleanup.sh"
- "start.sh"
- "decode-config-dev.py"

Diese Dateien sind eigene Projektdateien und müssen erhalten bleiben.

Nicht einfach "git clean" oder "git reset --hard" ausführen!

Vor einem Versionswechsel empfiehlt sich:

git status --short

So sieht man, welche eigenen Dateien vorhanden sind.

---

Mehrere Linux-Benutzer verwenden

decode-config kann von mehreren Linux-Benutzern unabhängig voneinander verwendet werden.

Beispielsweise:

/home/pi/decode-config
/home/jogi/decode-config

Jeder Benutzer hat dabei sein eigenes:

- decode-config-Repository
- Python-venv
- Turbo-Backup-Skript
- Backup-Verzeichnis

Die Decoder-Version muss bei jedem Benutzer separat aktualisiert werden.

Aktueller Projektstand

Benutzer| Decoder-Version| Status
"pi"| v16.0.0.0| ✅ Aktualisiert
"jogi"| v16.0.0.0| ✅ Aktualisiert

Beide Benutzer können damit dieselbe aktuelle Decoder-Version verwenden.

---

Hinweise und Fehlerbehandlung

HTTP 404 oder HTTP 418

Wenn beim Scan Meldungen wie diese erscheinen:

ERROR 418: Error on http GET request

ist das nicht automatisch ein echter Fehler.

Das Gerät antwortet zwar auf Port 80, bietet aber nicht den erwarteten Tasmota-Backup-Endpunkt an.

Das Turbo-Skript führt solche Geräte als übersprungen auf.

nmap: Kommando nicht gefunden

Beispiel:

./tasmota_turbo_backup.sh: nmap: Kommando nicht gefunden

Ursache: nmap ist nicht installiert oder nicht im PATH.

Lösung:

sudo apt install -y nmap

Virtuelle Umgebung bereits aktiv

Wenn du beim Erstellen der virtuellen Umgebung eine Fehlermeldung bekommst, prüfe zuerst, ob bereits eine Umgebung aktiviert ist.

Mit folgendem Befehl kannst du sie deaktivieren:

deactivate

Danach kannst du die Installation erneut prüfen.

Eine vorhandene virtuelle Umgebung sollte nicht vorschnell gelöscht werden.

fping und Berechtigungen

Das aktuelle Turbo-Backup-Skript verwendet nmap für die Suche nach Geräten. Ein fping-Fallback ist in der aktuellen Skriptversion nicht vorgesehen.

---

Nutzung ohne virtuelle Umgebung

Eine virtuelle Umgebung ist grundsätzlich empfehlenswert, weil sie die Python-Pakete vom restlichen System trennt.

Wer trotzdem ohne venv arbeiten möchte, benötigt die passenden Python-Abhängigkeiten systemweit.

Python und pip installieren:

sudo apt update
sudo apt install -y python3 python3-pip nmap

Die Abhängigkeiten von decode-config müssen anschließend für das verwendete System-Python installiert werden.

Achtung: Bei aktuellen Debian-Versionen kann eine systemweite pip-Installation durch die System-Python-Verwaltung eingeschränkt sein. Deshalb wird für dieses Projekt ausdrücklich die Installation mit venv empfohlen.

---

Benutzer zur sudo-Gruppe hinzufügen

Falls ein Benutzer keine sudo-Rechte besitzt, kann ein Administrator ihn zur sudo-Gruppe hinzufügen.

Als root anmelden:

ssh root@hostname

Benutzer hinzufügen:

usermod -aG sudo BENUTZERNAME

Danach abmelden und erneut anmelden.

Überprüfen:

groups

sudo whoami

Die erwartete Ausgabe des letzten Befehls lautet:

root

⚠️ Ein Benutzer mit sudo-Rechten kann weitreichende Systemänderungen durchführen. Diese Rechte nur vertrauenswürdigen Benutzern geben.

---

Lizenz

MIT License

Copyright (c) 2025 jogiesp

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, subject to the following conditions:

---

Mitwirken und Special Thanks

Fühl dich frei, das Skript zu verbessern, Fehler zu melden oder lustige Emojis einzubauen. 😄

🏆 Special Thanks

- "Tasmota" (https://t.me/tasmota)
- "Tasmota-DE" (https://t.me/TasmotaDE)
- "curzon01" (https://github.com/tasmota/decode-config)
- "decode-config – GitHub" (https://github.com/tasmota/decode-config)

Viel Spaß beim Sichern deiner Tasmota-Geräte – und immer schön die Backups behalten! ⚡
