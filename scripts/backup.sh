#!/bin/bash
cd "$HOME/kurs-simple" || exit 1
tar -czf backup/kurs_$(date +%F).tar.gz data logs
echo "$(date '+%F %H:%M') BACKUP OK" >> logs/kurs.log
