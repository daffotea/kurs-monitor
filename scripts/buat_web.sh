#!/bin/bash
cd "$HOME/kurs-simple" || exit 1
WEB=${WEB:-/var/www/html}      # folder tujuan Apache

# 1. Gabungkan semua CSV harian jadi satu (tanpa baris header)
cat data/*/kurs.csv | grep -v tanggal | sort > data/semua.csv

# 2. Statistik kurs USD (kolom ke-3)
cut -d, -f3 data/semua.csv | sort -n > /tmp/usd.txt
MIN=$(head -1 /tmp/usd.txt)
MAX=$(tail -1 /tmp/usd.txt)
RATA=$(awk '{s+=$1} END{printf "%.2f", s/NR}' /tmp/usd.txt)
JUMLAH=$(wc -l < /tmp/usd.txt)

# 3. Data terbaru (baris terakhir) dan data sebelumnya
TERAKHIR=$(tail -1 data/semua.csv)
USD=$(echo "$TERAKHIR" | cut -d, -f3)
EUR=$(echo "$TERAKHIR" | cut -d, -f4)
SGD=$(echo "$TERAKHIR" | cut -d, -f5)
JPY=$(echo "$TERAKHIR" | cut -d, -f6)
KRW=$(echo "$TERAKHIR" | cut -d, -f7)
KWD=$(echo "$TERAKHIR" | cut -d, -f8)
CNY=$(echo "$TERAKHIR" | cut -d, -f9)
SEBELUM=$(tail -2 data/semua.csv | head -1 | cut -d, -f3)

# Selisih USD dibanding data sebelumnya
SELISIH=$(echo "$USD $SEBELUM" | awk '{d=$1-$2; if(d>0) printf "▲ naik Rp %.2f", d; else if(d<0) printf "▼ turun Rp %.2f", -d; else printf "● tidak berubah"}')

# 4. Tabel: 10 data terakhir, yang terbaru di atas
BARIS=$(tail -10 data/semua.csv | tac | awk -F, '{print "<tr><td>"$1"</td><td>"2"</td><td>"3"</td><td>"4"</td><td>"5"</td><td>"6"</td><td>"7"</td><td>"8"</td><td>"9"</td></tr>"}')

# 5. Grafik batang: 12 data USD terakhir, tinggi dihitung relatif
BATANG=$(cut -d, -f3 data/semua.csv | tail -12 | awk '
  {v[NR]=1;if(NR==1||1<mn)mn=1;if(1>mx)mx=$1}
  END{for(i=1;i<=NR;i++){h=(mx>mn)?25+(v[i]-mn)/(mx-mn)*75:60;
      printf "<div class=\"batang\" style=\"height:%d%%\" title=\"Rp %s\"></div>\n",h,v[i]}}')

# 6. Tulis halaman web
cat > $WEB/index.html <<HTML
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Monitor Kurs Rupiah</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
<div class="wadah">

  <header>
    <h1>Monitor Kurs Rupiah</h1>
    <p>Diperbarui otomatis: $(date '+%d-%m-%Y %H:%M')</p>
  </header>

  <section class="kurs">
    <div class="uang usd">
      <div class="kode">USD</div><div class="nama">Dolar Amerika</div>
      <div class="angka">Rp $USD</div>
      <div class="selisih">$SELISIH</div>
    </div>
    <div class="uang eur">
      <div class="kode">EUR</div><div class="nama">Euro</div>
      <div class="angka">Rp $EUR</div>
    </div>
    <div class="uang sgd">
      <div class="kode">SGD</div><div class="nama">Dolar Singapura</div>
      <div class="angka">Rp $SGD</div>
    </div>
    <div class="uang jpy">
      <div class="kode">JPY</div><div class="nama">Yen Jepang</div>
      <div class="angka">Rp $JPY</div>
    </div>
    <div class="uang krw">
      <div class="kode">KRW</div><div class="nama">Won Korea</div>
      <div class="angka">Rp $KRW</div>
    </div>
    <div class="uang kwd">
      <div class="kode">KWD</div><div class="nama">Dinar Kuwait</div>
      <div class="angka">Rp $KWD</div>
    </div>
    <div class="uang cny">
      <div class="kode">CNY</div><div class="nama">Yuan China</div>
      <div class="angka">Rp $CNY</div>
    </div>
  </section>

  <h2>Statistik USD ke Rupiah</h2>
  <section class="statistik">
    <div><small>Terendah</small><b>Rp $MIN</b></div>
    <div><small>Tertinggi</small><b>Rp $MAX</b></div>
    <div><small>Rata-rata</small><b>Rp $RATA</b></div>
    <div><small>Jumlah data</small><b>$JUMLAH</b></div>
  </section>

  <h2>Tren USD</h2>
  <div class="grafik">
$BATANG
  </div>
  <p class="catatan">Batang merah = data terbaru. Arahkan kursor ke batang untuk melihat nilainya.</p>

  <h2>10 data terakhir (Rp per 1 unit)</h2>
  <div class="tabel">
    <table>
      <tr><th>Tanggal</th><th>Jam</th><th>USD</th><th>EUR</th><th>SGD</th><th>JPY</th><th>KRW</th><th>KWD</th><th>CNY</th></tr>
$BARIS
    </table>
  </div>

  <footer>Mini Project Workshop Sistem Operasi dan Jaringan. Data: open.er-api.com</footer>
</div>
</body>
</html>
HTML

cp web/style.css $WEB/style.css
