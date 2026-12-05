🚀 Tasmota Turbo Backup

"Tasmota Backup" (https://img.shields.io/badge/Tasmota-Backup-blue?style=flat-square)
"decode-config" (https://img.shields.io/badge/decode--config-v16.0.0.0-brightgreen?style=flat-square)
"Python" (https://img.shields.io/badge/Python-3.x-blue?style=flat-square)
"Platform" (https://img.shields.io/badge/Platform-Raspberry%20Pi-red?style=flat-square)

Automatisches und zuverlässiges Backup aller erreichbaren Tasmota-Geräte im lokalen Netzwerk.

Das Tasmota Turbo Backup durchsucht das Netzwerk, erkennt erreichbare Geräte und erstellt parallel Sicherungen ihrer Konfigurationen. Jedes Backup wird anschließend überprüft, bevor es dauerhaft im Backup-Verzeichnis gespeichert wird.

---

📑 Inhaltsverzeichnis

- "✨ Funktionen" (#-funktionen)
- "📂 Projektstruktur" (#-projektstruktur)
- "⚙️ Voraussetzungen" (#️-voraussetzungen)
- "📦 Installation" (#-installation)
- "🚀 Backup starten" (#-backup-starten)
- "📁 Backup-Dateien" (#-backup-dateien)
- "🔄 decode-config aktualisieren" (#-decode-config-aktualisieren)
- "👥 Mehrere Linux-Benutzer" (#-mehrere-linux-benutzer)
- "ℹ️ Hinweise und Fehlerbehandlung" (#️-hinweise-und-fehlerbehandlung)
- "🛡️ Datensicherheit" (#️-datensicherheit)
- "📜 Lizenz und Dank" (#-lizenz-und-dank)

---

✨ Funktionen

- 🔍 Automatische Netzwerksuche im lokalen Netzwerk
- 🌐 Suche im Subnetz "192.168.178.0/24"
- 🚫 Router "192.168.178.1" wird ausgeschlossen
- ⚡ Bis zu 4 parallele Backups
- ⏱️ Zeitlimit von 20 Sekunden pro Gerät
- 💾 Sicherung der Tasmota-Konfiguration im DMP-Format
- 🔎 Automatische Überprüfung jedes erstellten Backups
- 📋 Prüfung durch anschließendes Dekodieren der DMP-Datei in JSON
- ✅ Nur erfolgreich geprüfte Backups werden übernommen
- ℹ️ Nicht kompatible Geräte werden als übersprungen angezeigt
- ❌ Echte Backup-Fehler werden separat aufgeführt
- 📊 Übersichtliche Abschlusszusammenfassung
- 🗂️ Vorhandene Backups bleiben erhalten
- 🛑 Kein automatisches Löschen alter Backups

📊 Abschlussübersicht

Am Ende des Durchlaufs zeigt das Skript eine Zusammenfassung:

- Anzahl der gescannten Kandidaten
- Anzahl erfolgreicher Backups
- Anzahl übersprungener Geräte
- Anzahl tatsächlicher Backup-Fehler
- Backup-Verzeichnis
- Hinweis, dass alte Backups erhalten bleiben

Die Zusammenfassung erscheint ganz am Ende der Ausgabe.

---

📂 Projektstruktur

Das Projekt befindet sich im Home-Verzeichnis des jeweiligen Linux-Benutzers:

~/decode-config/
│
├── decode-config.py
├── decode-config-dev.py
├── start.sh
├── tasmota_auto.sh
├── tasmota_cleanup.sh
├── tasmota_turbo_backup.sh
│
├── venv/
│
└── tasmota/
    ├── *.dmp
    └── weitere Sicherungsdateien

Die DMP-Dateien werden im Verzeichnis "~/decode-config/tasmota/" gespeichert.

---

⚙️ Voraussetzungen

Benötigt werden:

- Raspberry Pi oder Linux-System
- Python 3
- Git
- Nmap
- decode-config
- Netzwerkzugriff auf die Tasmota-Geräte

Benötigte Pakete installieren

sudo apt update
sudo apt install git python3 python3-venv python3-pip nmap -y

---

📦 Installation

1. decode-config herunterladen

git clone https://github.com/tasmota/decode-config.git ~/decode-config

2. In das Projektverzeichnis wechseln

cd ~/decode-config

3. Virtuelle Python-Umgebung erstellen

python3 -m venv venv

4. Benötigte Python-Pakete installieren

./venv/bin/python -m pip install -r requirements.txt

5. Version überprüfen

./venv/bin/python decode-config.py --version

Aktuelle verwendete Version:

decode-config.py v16.0.0.0

6. Nmap überprüfen

nmap --version

---

🚀 Backup starten

In das Projektverzeichnis wechseln:

cd ~/decode-config

Skript ausführbar machen:

chmod +x tasmota_turbo_backup.sh

Backup starten:

./tasmota_turbo_backup.sh

Das Skript sucht automatisch nach erreichbaren Geräten im konfigurierten Netzwerk und beginnt anschließend mit den Backups.

Es ist keine manuelle Eingabe der einzelnen Geräte-IP-Adressen erforderlich.

---

📁 Backup-Dateien

Die Sicherungen werden hier abgelegt:

~/decode-config/tasmota/

Die Dateinamen enthalten wichtige Informationen zum jeweiligen Gerät:

tasmota-Gerätename-MAC-Adresse-Firmware_Datum.dmp

Beispiel:

tasmota-Kuelschrank-17C4B4-1204-Kuelschrank_tasmota-16.0.0_20261204.dmp

Die DMP-Dateien enthalten die gesicherten Gerätekonfigurationen.

🔎 Backup überprüfen und dekodieren

Eine vorhandene DMP-Datei kann mit decode-config in eine JSON-Datei umgewandelt werden.

Beispiel:

./venv/bin/python decode-config.py \
-s "tasmota/DEINE_BACKUP_DATEI.dmp" \
-o "tasmota/DEINE_BACKUP_DATEI.json" \
-t json

Die JSON-Datei kann anschließend zur Kontrolle und Analyse der Konfiguration verwendet werden.

---

🔄 decode-config aktualisieren

Das Projekt verwendet die offizielle Version von decode-config.

Aktuell eingesetzt wird Version "v16.0.0.0".

Update durchführen

cd ~/decode-config

Neue Tags vom offiziellen Repository abrufen:

git fetch --tags origin

Auf die gewünschte Version wechseln:

git switch --detach v16.0.0

Python-Abhängigkeiten aktualisieren:

./venv/bin/python -m pip install -r requirements.txt

Version überprüfen:

./venv/bin/python decode-config.py --version

⚠️ Wichtiger Hinweis zum Update

Eigene Skripte und vorhandene Backups müssen erhalten bleiben.

Folgende Befehle dürfen nicht verwendet werden:

git clean
git reset --hard

Diese Befehle können eigene Dateien oder Änderungen entfernen.

Das Update erfolgt deshalb bewusst ohne das Löschen eigener Skripte oder vorhandener Backup-Dateien.

---

👥 Mehrere Linux-Benutzer

Das Projekt kann von mehreren Linux-Benutzern unabhängig voneinander verwendet werden.

Aktuell wird es auf dem Raspberry Pi von zwei Benutzern genutzt:

Benutzer| Projektverzeichnis
pi| "/home/pi/decode-config"
jogi| "/home/jogi/decode-config"

Jeder Benutzer besitzt seine eigene:

- decode-config-Installation
- Python-Umgebung
- Skriptsammlung
- Backup-Sammlung

Dadurch bleiben die Projekte und Sicherungen voneinander getrennt.

Beide Installationen verwenden decode-config "v16.0.0.0".

---

ℹ️ Hinweise und Fehlerbehandlung

Nicht jedes gefundene Gerät ist ein Tasmota-Gerät

Die Netzwerksuche erkennt zunächst erreichbare Geräte mit offenem Port 80.

Deshalb können auch Geräte gefunden werden, auf denen keine Tasmota-Firmware läuft.

Das ist beabsichtigt und kein Fehler der Netzwerksuche.

HTTP 404 und HTTP 418

Einige Geräte antworten mit HTTP 404 oder HTTP 418.

Das bedeutet, dass der benötigte Backup-Zugriff nicht verfügbar ist.

Solche Geräte werden als übersprungen angezeigt und nicht als echte Backup-Fehler gezählt.

Echte Backup-Fehler

Wenn ein Backup nicht erstellt oder nicht erfolgreich überprüft werden kann, wird dies als tatsächlicher Fehler aufgeführt.

So lässt sich am Ende unterscheiden zwischen:

- Erfolgreichen Backups
- Nicht kompatiblen oder übersprungenen Geräten
- Tatsächlichen Fehlern

---

🛡️ Datensicherheit

Ein wichtiger Grundsatz dieses Projekts:

Vorhandene Backups werden niemals automatisch gelöscht.

Das Skript erstellt neue Sicherungen und überprüft diese.

Alte Sicherungen bleiben erhalten, auch wenn ein Gerät vorübergehend nicht erreichbar ist oder nicht mehr im Netzwerk gefunden wird.

Das automatische Löschen alter Backups ist deaktiviert.

Dadurch bleiben frühere Konfigurationsstände für spätere Vergleiche und Wiederherstellungen verfügbar.

---

📜 Lizenz und Dank

Dieses Projekt verwendet das offizielle Open-Source-Projekt:

"decode-config von Tasmota" (https://github.com/tasmota/decode-config)

Ein besonderer Dank geht an Norbert Richter für die Entwicklung von decode-config.

Weitere Informationen:

- "Tasmota GitHub" (https://github.com/arendst/Tasmota)
- "decode-config GitHub" (https://github.com/tasmota/decode-config)
- "Shields.io – Badges" (https://shields.io/)

---

Viel Erfolg mit dem Tasmota Turbo Backup! 🚀

Automatisch sichern. Zuverlässig prüfen. Alte Backups behalten.
