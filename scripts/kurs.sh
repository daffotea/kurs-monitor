#!/bin/bash
cd "$HOME/kurs-simple" || exit 1

TGL=$(date +%F)          # contoh: 2026-12-14
JAM=$(date +%H:%M)
mkdir -p data/$TGL

# 1. Cek internet dulu
if ! ping -c 1 -W 3 8.8.8.8 > /dev/null 2>&1; then
  echo "$TGL $JAM GAGAL: tidak ada internet" >> logs/kurs.log
  exit 1
fi

# 2. Ambil data mentah dari API
RAW=data/$TGL/raw_$(date +%H%M).json
curl -s --max-time 20 https://open.er-api.com/v6/latest/USD > $RAW

# 3. Ambil angka yang dibutuhkan (text processing)
IDR=$(grep -o '"IDR":[0-9.]*' $RAW | cut -d: -f2)
EUR=$(grep -o '"EUR":[0-9.]*' $RAW | cut -d: -f2)
SGD=$(grep -o '"SGD":[0-9.]*' $RAW | cut -d: -f2)
JPY=$(grep -o '"JPY":[0-9.]*' $RAW | cut -d: -f2)
KRW=$(grep -o '"KRW":[0-9.]*' $RAW | cut -d: -f2)
KWD=$(grep -o '"KWD":[0-9.]*' $RAW | cut -d: -f2)
CNY=$(grep -o '"CNY":[0-9.]*' $RAW | cut -d: -f2)
# 4. Kalau gagal ambil angka, catat lalu berhenti
if [ -z "$IDR" ]; then
  echo "$TGL $JAM GAGAL: data API tidak valid" >> logs/kurs.log
  exit 1
fi

# 5. Hitung berapa rupiah untuk setiap mata uang
EUR_IDR=$(echo "$IDR $EUR" | awk '{printf "%.2f", $1/$2}')
SGD_IDR=$(echo "$IDR $SGD" | awk '{printf "%.2f", $1/$2}')
JPY_IDR=$(echo "$IDR $JPY" | awk '{printf "%.2f", $1/$2}')
KRW_IDR=$(echo "$IDR $KRW" | awk '{printf "%.2f", $1/$2}')
KWD_IDR=$(echo "$IDR $KWD" | awk '{printf "%.2f", $1/$2}')
CNY_IDR=$(echo "$IDR $CNY" | awk '{printf "%.2f", $1/$2}')

# 6. Simpan ke CSV (buat header kalau file belum ada)
CSV=data/$TGL/kurs.csv
[ -f $CSV ] || echo "tanggal,jam,USD,EUR,SGD,JPY,KRW,KWD,CNY" > $CSV
echo "$TGL,$JAM,$IDR,$EUR_IDR,$SGD_IDR,$JPY_IDR,$KRW_IDR,$KWD_IDR,$CNY_IDR" >> $CSV

echo "$TGL $JAM OK: data tersimpan" >> logs/kurs.log
echo "$TGL $JAM mem=$(free -m | awk '/Mem/{print $3"MB"}') disk=$(df -h / | awk 'NR==2{print $5}')" >> logs/resource.log
