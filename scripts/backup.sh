#!/bin/bash
cd "$HOME/kurs-simple" || exit 1

TGL=$(date +%F)
OUT=backup/$TGL
mkdir -p "$OUT" logs
TMP=$(mktemp -d) || exit 1
trap 'rm -rf "$TMP"' EXIT
GAGAL=0

# 1. Data raw (JSON asli dari API, hari ini)
tar -czf "$OUT/data_raw.tar.gz" data/$TGL/raw_*.json || GAGAL=1

# 2. Data clean (CSV hari ini + gabungan)
CLEAN="data/$TGL/kurs.csv"
[ -f data/semua.csv ] && CLEAN="$CLEAN data/semua.csv"
tar -czf "$OUT/data_clean.tar.gz" $CLEAN || GAGAL=1

# 3. Pipeline (script, file web, jadwal cron)
crontab -l > "$TMP/crontab.txt" 2>/dev/null
tar -czf "$OUT/pipeline.tar.gz" scripts web -C "$TMP" crontab.txt || GAGAL=1

# 4. Log pipeline (update log, memory log, syslog)
journalctl --since "$TGL 00:00:00" --no-pager > "$TMP/syslog.txt" 2>/dev/null
[ -s "$TMP/syslog.txt" ] || cp /var/log/syslog "$TMP/syslog.txt" || GAGAL=1
tar -czf "$OUT/log.tar.gz" logs -C "$TMP" syslog.txt || GAGAL=1

if [ $GAGAL -eq 0 ]; then STATUS="OK"; else STATUS="GAGAL: ada yang tidak terbackup"; fi
echo "$TGL $(date +%H:%M) BACKUP $STATUS" >> logs/kurs.log
exit $GAGAL
