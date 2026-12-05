#!/bin/bash
cd ~/decode-config/tasmota || exit 1

declare -A newest_date
declare -A newest_file

for f in *.dmp; do
  [ -e "$f" ] || continue
  date=$(echo "$f" | grep -oE '_[0-9]{8}\.dmp$' | tr -d '_.dmp')
  base=$(echo "$f" | sed -E 's/_[0-9]{8}\.dmp$//; s/-[0-9]+(\.[0-9]+)*$//')
  if [ -z "${newest_date[$base]}" ] || [ "$date" -gt "${newest_date[$base]}" ]; then
    newest_date[$base]=$date
    newest_file[$base]=$f
  fi
done

echo "Werde BEHALTEN:"
for k in "${!newest_file[@]}"; do echo "  ${newest_file[$k]}"; done

echo ""
echo "Werde LOESCHEN:"
to_delete=()
for f in *.dmp; do
  keep=0
  for k in "${!newest_file[@]}"; do
    [ "${newest_file[$k]}" == "$f" ] && keep=1 && break
  done
  [ "$keep" -eq 0 ] && to_delete+=("$f") && echo "  $f"
done

if [ ${#to_delete[@]} -eq 0 ]; then
  echo "Nichts zu loeschen."
  exit 0
fi

read -p "Fortfahren und loeschen? (j/n) " confirm
if [ "$confirm" == "j" ]; then
  for f in "${to_delete[@]}"; do rm -v "$f"; done
  echo "Fertig."
else
  echo "Abgebrochen, nichts geloescht."
fi
pi@xrapberri:~/decode-config $
