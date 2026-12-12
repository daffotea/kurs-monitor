#!/bin/bash
cd "$HOME/kurs-simple" || exit 1
mkdir -p logs
log() { echo "$(date '+%F %H:%M') $1" >> logs/push.log; }

git add -A
if ! git diff --cached --quiet; then
  git commit -q -m "auto: update $(date '+%F %H:%M')" || { log "GAGAL: commit"; exit 1; }
fi

# ambil dulu perubahan dari GitHub supaya tidak ditolak saat push
if ! git pull -q --rebase --autostash origin main 2>> logs/push.log; then
  git rebase --abort 2>/dev/null
  log "GAGAL: pull"
  exit 1
fi

if git push -q origin main 2>> logs/push.log; then
  log "OK: push"
else
  log "GAGAL: push"
  exit 1
fi
