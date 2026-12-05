#!/bin/bash
BACKUP_DIR=~/decode-config/tasmota
mkdir -p "$BACKUP_DIR"

if [ -f ~/decode-config/venv/bin/activate ]; then
  source ~/decode-config/venv/bin/activate
fi

SUBNET="192.168.178.0/24"
ROUTER_IP="192.168.178.1"
CONCURRENCY=10
TODAY=$(date +%Y%m%d)

echo "1) Scanne Hosts mit offenem Port 80..."
nmap -p 80 --open -T4 --max-retries 1 -oG - $SUBNET \
  | awk '/Ports:/{print $2}' | grep -v "^$ROUTER_IP$" > /tmp/tasmota_candidates.txt

if [ ! -s /tmp/tasmota_candidates.txt ]; then
  echo "Keine Hosts gefunden. Fallback: fping-Scan..."
  fping -a -g 192.168.178.2 192.168.178.254 2>/dev/null | grep -v "^$ROUTER_IP$" > /tmp/tasmota_candidates.txt || true
fi

echo "2) Filtere echte Tasmota-Geraete..."
> /tmp/tasmota_confirmed.txt
for ip in $(cat /tmp/tasmota_candidates.txt); do
  if curl -s -m 3 "http://$ip/" | grep -qi tasmota; then
    echo "$ip" >> /tmp/tasmota_confirmed.txt
  fi
done

echo "Bestaetigte Tasmota-Geraete:"
cat /tmp/tasmota_confirmed.txt

backup_one() {
  ip="$1"
  echo "==> Starte Backup fuer $ip"
  python ~/decode-config/decode-config-dev.py -s "$ip" -t dmp \
    --backup-file "$BACKUP_DIR/tasmota-@H-@f-@v_$TODAY.dmp"
  rc=$?
  if [ $rc -eq 0 ]; then
    echo "Backup erfolgreich: $ip"
  else
    echo "Fehler bei $ip (Exit $rc)"
  fi
}
export -f backup_one
export BACKUP_DIR
export TODAY

if command -v parallel >/dev/null 2>&1; then
  cat /tmp/tasmota_confirmed.txt | parallel -j $CONCURRENCY --no-notice backup_one {}
else
  cat /tmp/tasmota_confirmed.txt | xargs -P $CONCURRENCY -I{} bash -c 'backup_one "$@"' _ {}
fi

echo "Fertig! Alle Backups liegen in $BACKUP_DIR"
