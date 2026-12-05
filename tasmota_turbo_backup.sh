#!/bin/bash

# ==================================================
# TASMOTA TURBO-BACKUP
# Sichere Version mit Ergebniszaehler
# ==================================================

BACKUP_DIR="$HOME/decode-config/tasmota"
DECODER="$HOME/decode-config/decode-config.py"
PYTHON="$HOME/decode-config/venv/bin/python"

SUBNET="192.168.178.0/24"
ROUTER_IP="192.168.178.1"

CONCURRENCY=4
PER_HOST_TIMEOUT=20
TODAY=$(date +%Y%m%d)

mkdir -p "$BACKUP_DIR"

echo "=========================================="
echo " TASMOTA TURBO-BACKUP"
echo "=========================================="
echo "Datum: $TODAY"
echo "Parallele Backups: $CONCURRENCY"
echo

# Voraussetzungen pruefen
for cmd in nmap timeout; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "FEHLER: $cmd ist nicht installiert."
        exit 1
    fi
done

if [ ! -x "$PYTHON" ] || [ ! -f "$DECODER" ]; then
    echo "FEHLER: Python oder decode-config.py fehlt."
    exit 1
fi

# Ergebnisverzeichnis fuer parallele Prozesse
RESULTS_DIR=$(mktemp -d)

# ------------------------------------------
# Netzwerk durchsuchen
# ------------------------------------------

echo "1) Suche Geraete mit offenem Port 80..."

CANDIDATES=$(mktemp)

nmap -p 80 --open -T4 --max-retries 1 -oG - "$SUBNET" \
    | awk '/Ports:/{print $2}' \
    | grep -v "^$ROUTER_IP$" \
    | sort -u > "$CANDIDATES"

if [ ! -s "$CANDIDATES" ]; then
    echo "Keine Geraete mit offenem Port 80 gefunden."
    rm -f "$CANDIDATES"
    rm -rf "$RESULTS_DIR"
    exit 0
fi

echo
echo "Gefundene Kandidaten:"
cat "$CANDIDATES"
echo

# ------------------------------------------
# Einzelnes Geraet sichern und pruefen
# ------------------------------------------

backup_one() {
    local ip="$1"
    local workdir
    local logfile
    local checkfile
    local dmp
    local rc
    local status="error"

    workdir=$(mktemp -d "$BACKUP_DIR/.work_XXXXXX") || {
        echo "❌ $ip: Arbeitsverzeichnis konnte nicht erstellt werden."
        echo "error" > "$RESULTS_DIR/$ip"
        return 1
    }

    logfile="$workdir/backup.log"
    checkfile="$workdir/pruefung.json"

    echo "🔄 Pruefe $ip ..."

    if timeout "${PER_HOST_TIMEOUT}s" \
        "$PYTHON" "$DECODER" \
        -s "$ip" -t dmp \
        --backup-file "$workdir/tasmota-@H-@f-@v_$TODAY.dmp" \
        >"$logfile" 2>&1; then

        dmp=$(find "$workdir" -maxdepth 1 -type f -name '*.dmp' -print -quit)

        if [ -z "$dmp" ]; then
            if grep -Eq 'ERROR 404|ERROR 418' "$logfile"; then
                echo "ℹ️ $ip: Kein kompatibler Tasmota-Backup-Endpunkt – übersprungen."
                status="skipped"
            else
                echo "❌ $ip: Keine Backup-Datei erzeugt."
                cat "$logfile"
            fi
        elif "$PYTHON" "$DECODER" \
            -s "$dmp" -t json -o "$checkfile" \
            >>"$logfile" 2>&1; then

            if mv -f -- "$dmp" "$BACKUP_DIR/$(basename "$dmp")"; then
                echo "✅ $ip: Backup erfolgreich erstellt und geprüft."
                status="success"
            else
                echo "❌ $ip: Backup konnte nicht gespeichert werden."
                cat "$logfile"
            fi
        else
            echo "❌ $ip: Backup erstellt, aber Prüfung fehlgeschlagen!"
            cat "$logfile"
        fi

    else
        rc=$?

        if [ "$rc" -eq 124 ]; then
            echo "⏱️ $ip: Zeitüberschreitung – Gerät antwortet zu langsam."
        elif grep -Eq 'ERROR 404|ERROR 418' "$logfile"; then
            echo "ℹ️ $ip: Kein kompatibler Tasmota-Backup-Endpunkt – übersprungen."
            status="skipped"
        else
            echo "❌ $ip: Backup fehlgeschlagen (Exit $rc)."
            cat "$logfile"
        fi
    fi

    echo "$status" > "$RESULTS_DIR/$ip"
    rm -rf "$workdir"

    [ "$status" = "success" ]
}

export -f backup_one
export BACKUP_DIR DECODER PYTHON TODAY PER_HOST_TIMEOUT RESULTS_DIR

# ------------------------------------------
# Backups parallel ausfuehren
# ------------------------------------------

echo "2) Starte Backup-Durchlauf..."
echo

if command -v parallel >/dev/null 2>&1; then
    parallel -j "$CONCURRENCY" --no-notice backup_one {} :::: "$CANDIDATES"
else
    xargs -r -P "$CONCURRENCY" -I{} \
        bash -c 'backup_one "$@"' _ {} < "$CANDIDATES"
fi

# ------------------------------------------
# Ergebnisse auszaehlen
# ------------------------------------------

SUCCESS=0
SKIPPED=0
ERRORS=0

for result in "$RESULTS_DIR"/*; do
    [ -f "$result" ] || continue

    case "$(cat "$result")" in
        success) SUCCESS=$((SUCCESS + 1)) ;;
        skipped) SKIPPED=$((SKIPPED + 1)) ;;
        *)       ERRORS=$((ERRORS + 1)) ;;
    esac
done

TOTAL=$((SUCCESS + SKIPPED + ERRORS))

rm -f "$CANDIDATES"
rm -rf "$RESULTS_DIR"

# ------------------------------------------
# Abschluss
# ------------------------------------------

echo
echo "=========================================="
echo " BACKUP-ZUSAMMENFASSUNG"
echo "=========================================="
printf "Gescannte Kandidaten:         %d\n" "$TOTAL"
printf "✅ Erfolgreiche Backups:       %d\n" "$SUCCESS"
printf "ℹ️ Übersprungene Geräte:       %d\n" "$SKIPPED"
printf "❌ Echte Backup-Fehler:        %d\n" "$ERRORS"
echo
echo "Alte Backups:                 erhalten"
echo "Automatisches Löschen:        deaktiviert"
echo
echo "Backup-Verzeichnis:"
echo "$BACKUP_DIR"
echo
echo "=========================================="
echo " TASMOTA TURBO-BACKUP FERTIG!"
echo "=========================================="
echo
echo "Vorhandene DMP-Dateien:"
ls -lh "$BACKUP_DIR"/*.dmp 2>/dev/null || true
echo
echo "Fertig! 👍"
EOF
