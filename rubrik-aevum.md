# RUBRIK-REVIEW — AmanBayar, putaran 1 (4 Des 2026, self-review jujur)

Dinilai terhadap rubrik resmi Aevum /100. Format tiap kriteria "Nama: N/10"
sesuai gerbang submit. Skor di bawah adalah penilaian diri — BUKAN skor juri.

- UX: 8/10 — demo web satu halaman, alur 4 langkah jelas, status escrow
  dibaca live dari chain; belum diuji di browser nyata + belum ada polish mobile.
- Demo: 8/10 — alur penuh jalan di fork Aevum dengan tUSD8 asli + tx hash
  tercatat; belum di testnet asli (faucet) dan belum ada video demo.
- Dokumentasi: 9/10 — README + arsitektur + DEMO-REPORT + dossier ATM +
  riset builder; langkah reproduksi lengkap dengan perintah.
- Inovasi: 8/10 — escrow milestone belum diambil peserta terlihat mana pun;
  tapi escrow sendiri pola yang dikenal — pembeda utamanya momen wow
  "lihat dulu, kerja kemudian" + klaim otomatis saat klien hilang.
- Technical quality: 9/10 — 18/18 tes lolos (16 unit + 2 fork tUSD8 asli),
  Shanghai-safe, tanpa library eksternal, reentrancy guard, tidak ada backdoor.
- Real-world utility: 8/10 — freelancer dibayar telat/tidak dibayar adalah
  masalah nyata; belum ada pengguna nyata yang mencoba.
- Safety: 9/10 — dana terkunci di kontrak, arbiter tidak bisa mengambil dana,
  cap 20 milestone, deadline wajib masa depan, cancel hanya saat belum tersentuh.

Perkiraan total: UX 12/15 + Demo 8/10 + Dokumentasi 9/10 + Inovasi 16/20 +
Technical 13,5/15 + Real-world 12/15 + Safety 13,5/15 = ~84/100 (self-review,
bukan skor juri). Target sebelum submit: video demo 3 menit + deploy testnet
asli + uji web di browser nyata → Demo naik ke 9/10.

---

# RUBRIK-REVIEW — AmanBayar, putaran 2 (5 Des 2026, ricek totalitas, perintah Mad: target 1–3)

Dinilai ulang jujur setelah perbaikan putaran 2 (bukan angka asal-asalan).
Bukti tiap skor ada di `DEMO-REPORT.md` (bagian "Putaran 2"), `forge test`,
dan `web-test/smoke.py`. Skor di bawah adalah penilaian diri — BUKAN skor juri.

- UX: 8/10 — tombol Batal ditambahkan, validasi input + cek jaringan di web,
  ethers di-vendor (halaman tidak lagi mati kalau CDN diblokir), smoke test
  Playwright 19/19 (desktop + mobile tanpa overflow). TETAP 8/10 karena uji
  MetaMask nyata + baca chain live di browser belum terjadi — itu menunggu
  deploy testnet asli. Naik ke 9/10 kalau uji MetaMask nyata lolos.
- Demo: 8/10 — alur penuh jalan di fork Aevum dengan tUSD8 asli + tx hash
  tercatat; TETAP 8/10 karena belum di testnet asli (klaim tQDAY via browser
  sedang jalan, pilihan Mad 5 Des 01:17 WIB) dan belum ada video demo.
  Naik ke 9,5/10 kalau deploy testnet + video 3 menit jadi.
- Dokumentasi: 9/10 — README + DEMO-REPORT diperbarui putaran 2 (status 5 Des,
  24 tes, vendor ethers, mlflow run id), dossier ATM + riset builder lengkap.
  TETAP 9/10: langkah reproduksi lengkap, yang kurang hanya alamat kontrak
  testnet asli (belum ada karena belum deploy).
- Inovasi: 8/10 — escrow milestone belum diambil peserta terlihat mana pun;
  pembeda "lihat dulu, kerja kemudian" + klaim otomatis saat klien hilang
  masih utuh. TETAP 8/10: escrow sendiri pola yang dikenal, dan 2 kompetitor
  (Brake 131 tes + live app + demo 3 menit; RelayPay deploy 20 Nov) sudah live
  ~2 minggu lebih dulu — kita mengejar, bukan memimpin.
- Technical quality: 9,5/10 — 24/24 tes lolos (22 unit + 2 fork tUSD8 asli),
  2 celah nyata ditutup putaran 2 (arbiter wajib pihak ketiga + guard
  escrow dibatalkan, masing-masing 3 tes baru), Shanghai-safe, tanpa library
  eksternal di kontrak, reentrancy guard, tidak ada backdoor. Naik dari 9/10
  karena celah yang ditemukan review putaran 2 benar-benar diperbaiki + dites.
- Real-world utility: 8/10 — freelancer dibayar telat/tidak dibayar adalah
  masalah nyata; TETAP 8/10 karena belum ada pengguna nyata yang mencoba.
- Safety: 9,5/10 — dana terkunci di kontrak, arbiter tidak bisa mengambil dana,
  arbiter kini WAJIB pihak ketiga (tidak bisa jadi klien/freelancer),
  escrow dibatalkan tidak bisa lagi diapa-apakan, cap 20 milestone, deadline
  wajib masa depan, cancel hanya saat belum tersentuh. Naik dari 9/10 karena
  celah arbiter-jadi-pihak ditutup di on-chain, bukan cuma di docs.

Perkiraan total putaran 2: UX 12/15 + Demo 8/10 + Dokumentasi 9/10 +
Inovasi 16/20 + Technical 14,25/15 + Real-world 12/15 + Safety 14,25/15 =
**~85,5/100** (self-review, bukan skor juri; putaran 1: ~84/100).

## Yang masih kurang buat posisi 1–3 (jujur)

1. **Deploy testnet asli** — pengungkit terbesar (+~3 poin: Demo 8→9,5 dan
   UX 8→9 lewat uji MetaMask nyata). Blokir: tQDAY belum masuk; klaim via
   browser sedang jalan (pilihan Mad). Begitu tQDAY masuk: deploy, verifikasi
   di explorer, update alamat kontrak di web + README, uji MetaMask nyata.
2. **Video demo 3 menit** — Brake sudah punya demo 3 menit; kita belum.
   Rekam setelah deploy testnet supaya videonya menunjukkan angka LIVE,
   bukan MOCK/fork.
3. **Uji MetaMask nyata + baca chain live** — ikut poin 1.
4. **Pendaftaran + submit DoraHacks** — belum dilakukan; deadline
   11 Des 2026 15:00 WIB. KYC/payout USDT dan negara yang dikecualikan belum
   terverifikasi — kalau saat submit diminta KYC/identitas/rekening:
   STOP, lapor Mad dulu.

Tanpa poin 1–2, Demo mentok di 8/10 dan entry kemungkinan mendarat di
tengah lapangan (~62 proyek terdaftar) — bukan 1–3. Dengan poin 1–3 jadi,
perkiraan naik ke ~89–90/100 dan bersaing di top 5. Tidak ada temuan putaran 2
yang butuh perubahan konsep, jadi tidak ada BLOCKER baru di PREFLIGHT.md.

---

# RUBRIK-REVIEW — AmanBayar, putaran 3 (6 Des 2026, review Hermes + perbaikan)

Review independen Hermes (via Gemini — satu-satunya jalur review yang jalan;
opencode/consensus/arena.ai tidak ada di VM, OpenClaude backend sama) menilai
entry ini ~77/100 (koreksi jujur penulis review: ~79–80/100 setelah koreksi
ERC20 untuk tUSD8 asli) vs self-review putaran 2 ~85,5/100 — self-score
dinilai inflated, terutama karena lubang rug-pull belum dinilai. Putaran 3
menutup lubang itu + 5 temuan lain. Bukti tiap skor ada di `DEMO-REPORT.md`
(bagian "Putaran 3"), `forge test`, `web-test/smoke.py`, dan
`REVIEW-JALUR-LAIN.md`. Skor di bawah adalah penilaian diri — BUKAN skor juri.

- UX: 9/10 — aksi per milestone dinamis dari `milestoneCount` on-chain,
  tombol Terima / Setujui batal, input fee arbiter, status "⏳ Menunggu
  transaksi…" anti double-click, validasi deadline bilangan bulat. Naik dari
  8/10. TETAP 9/10 (bukan 10): uji MetaMask nyata + baca chain live di browser
  belum terjadi — menunggu deploy testnet asli.
- Demo: 8/10 — alur penuh jalan di fork Aevum dengan tUSD8 asli + tx hash
  tercatat; TETAP 8/10 karena belum di testnet asli (klaim tQDAY via browser:
  Cloudflare Turnstile menolak sesi browser otomatis, menunggu Mad selesaikan
  captcha di browser langsung) dan belum ada video demo. Naik ke 9,5/10 kalau
  deploy testnet + video 3 menit jadi.
- Dokumentasi: 9,5/10 — README kini memuat alur Terima/batal bersama, fee
  arbiter, safe-transfer, dan bagian "Keputusan desain: sengketa
  pasca-deadline" dengan alasan; DEMO-REPORT putaran 3 lengkap. Naik dari 9/10.
  Yang kurang: alamat kontrak testnet asli (belum deploy).
- Inovasi: 8,5/10 — mekanisme `freelancerAccept` membuat momen wow "lihat
  dulu, kerja kemudian" menjadi JAMINAN on-chain, bukan sekadar tampilan —
  ini pembeda nyata dari escrow biasa. Naik dari 8/10. TETAP 8,5/10: escrow
  sendiri pola yang dikenal, dan Brake/RelayPay sudah live ~2 minggu lebih dulu.
- Technical quality: 9,5/10 — 39/39 tes lolos (37 unit + 2 fork tUSD8 asli),
  15 tes baru putaran 3, safe-transfer generik, cancel parsial, fee arbiter,
  aturan sengketa pasca-deadline, Shanghai-safe, tanpa library eksternal di
  kontrak, reentrancy guard di semua fungsi yang mengubah state termasuk
  `raiseDispute`. Naik dari 9,5/10? TETAP 9,5/10 — angka sama, isinya jauh
  lebih kuat (celah KRITIS ditutup, bukan polish).
- Real-world utility: 8/10 — freelancer dibayar telat/tidak dibayar adalah
  masalah nyata; TETAP 8/10 karena belum ada pengguna nyata yang mencoba.
- Safety: 9,5/10 — rug-pull via cancel sepihak DITUTUP (freelancerAccept +
  approveCancel), arbiter wajib pihak ketiga, escrow dibatalkan tidak bisa
  diapa-apakan, token fee-on-transfer ditolak di funding, arbiter tidak bisa
  mengambil dana kecuali fee opsional yang disepakati di awal. TETAP 9,5/10 —
  angka sama dengan putaran 2, tapi celah terbesarnya sudah tidak ada.

Perkiraan total putaran 3: UX 13,5/15 + Demo 8/10 + Dokumentasi 9,5/10 +
Inovasi 17/20 + Technical 14,25/15 + Real-world 12/15 + Safety 14,25/15 =
**~88,5/100** (self-review, bukan skor juri; putaran 2: ~85,5/100; Hermes:
~79–80/100 setelah koreksi).

## Yang masih kurang buat posisi 1–3 (jujur, putaran 3)

1. **Deploy testnet asli** — pengungkit terbesar (+~3 poin). Blokir: tQDAY
   belum masuk; klaim via browser mentok di Cloudflare Turnstile (menolak
   sesi browser otomatis 4x, menunggu Mad selesaikan captcha di browser
   langsung — tab faucet masih terbuka, alamat sudah terisi). Alternatif:
   faucet Discord `/faucet` (butuh akun Discord + role Verified) — keputusan
   Mad kalau jalur browser gagal.
2. **Video demo 3 menit** — naskah sudah ada (`NASKAH_VIDEO.md`); rekam
   setelah deploy testnet supaya menunjukkan angka LIVE.
3. **Repo GitHub publik** — BLOCKER suspensi akun tusk-digital-id (PREFLIGHT.md
   GAGAL, exit 1 — benar, jangan diakali). Mad memilih 5 Des 09:49 WIB:
   appeal GitHub ke support.github.com. Repo AmanBayar belum bisa dibuat
   sampai appeal berhasil atau ada keputusan lain.
4. **Pendaftaran + submit DoraHacks** — belum dilakukan; deadline
   11 Des 2026 15:00 WIB. KYC/payout USDT dan negara yang dikecualikan belum
   terverifikasi — kalau saat submit diminta KYC/identitas/rekening:
   STOP, lapor Mad dulu.

Tanpa poin 1–3, Demo mentok di 8/10 dan submit tidak bisa dilakukan sama
sekali (repo wajib) — entry tidak bisa bersaing. Dengan poin 1–4 jadi,
perkiraan ~91–92/100 dan bersaing di top 3. Tidak ada temuan putaran 3 yang
butuh perubahan konsep.

---

# RUBRIK-REVIEW — AmanBayar, putaran 4 (6 Des 2026 malam, bedah juara + lompatan "Kwitansi Kerja")

Bedah juara R4 (`BEDAH-JUARA-R4.md`) mengoreksi asumsi dasar putaran 1–3:
klaim "escrow milestone belum diambil peserta terlihat mana pun" (di rubrik
putaran 1–3) SALAH — sensus Aevum Clearing House atas 169 repo: Escrow 44.
Skor lapangan jujur ~78,5/100 (bukan self 88,5). Putaran 4 menjawab dengan
satu lompatan (Kwitansi Kerja) + pendukung wajib (korpus hostile, Slither,
invariant, CI). Bukti tiap skor ada di `DEMO-REPORT.md` (bagian "Putaran 4"),
`forge test`, `web-test/smoke.py`, `SECURITY.md`, dan
`script/Receipts{s,Claim}.s.sol`. Skor di bawah adalah penilaian diri —
BUKAN skor juri.

- UX: 9/10 — panel "Reputasi freelancer" (bagian 6) + bagian 7 "Coba Bobol
  AmanBayar" di web; smoke 27/27. TETAP 9/10 (bukan 10): uji MetaMask nyata +
  baca chain live di browser belum terjadi — menunggu deploy testnet asli.
- Demo: 8/10 — TETAP 8/10: alur penuh + kwitansi jalan di fork Aevum dengan
  tUSD8 asli dan skrip re-run dua langkah sukses on-chain, tapi belum di
  testnet asli dan belum ada video demo. Naik ke 9,5/10 kalau deploy testnet
  + video 3 menit (dengan segmen Kwitansi 30 detik) jadi.
- Dokumentasi: 10/10 — README kini memuat flowchart arsitektur, roadmap
  jujur, bagian korpus hostile, Kwitansi Kerja, dan keputusan desain; plus
  `SECURITY.md` (triage Slither lengkap) + dossier ATM yang dikoreksi.
  Naik dari 9,5/10. Yang kurang hanya alamat kontrak testnet asli (belum deploy).
- Inovasi: 8,5/10 — Kwitansi Kerja mengubah escrow dari brankas menjadi
  mesin reputasi portabel: belum ada dari ~44 escrow yang membangun reputasi
  freelancer on-chain dari kwitansi pembayaran (sensus tidak mencatat satu
  pun yang serupa — klaim ini dicatat sebagai "belum terlihat", BUKAN
  "tidak ada", sampai ada yang membuktikan sebaliknya). TETAP 8,5/10
  (target bedah 17–18/20 TIDAK tercapai penuh): lompatannya nyata, tapi
  belum ada pengguna nyata yang membuktikan klien berikutnya benar-benar
  memakai reputasi itu — nilai lompatan baru terbukti kalau ada yang
  menggunakannya. Naik ke 9/10 kalau ada bukti penggunaan (demo testnet
  dengan 2 klien berurutan membaca reputasi yang sama).
- Technical quality: 9,5/10 — 53/53 tes lolos (43 unit + 7 hostile + 2 fork
  tUSD8 asli + 1 invariant), Slither 0.11.6 13 INFO / 0 HIGH/MEDIUM,
  invariant 4 invariant lolos, CI workflow ditulis. TETAP 9,5/10 — angka
  sama, isinya jauh lebih kuat (bukti keamanan kini korpus serangan yang
  bisa di-re-run, bukan klaim).
- Real-world utility: 8,5/10 — Kwitansi Kerja menjawab masalah nyata kedua
  freelancer: bukan cuma "dibayar atau tidak", tapi "reputasi saya ikut saya
  ke klien berikutnya" (portabel, bukan terkunci di satu platform). Naik
  dari 8/10. TETAP 8,5/10: belum ada pengguna nyata yang mencoba.
- Safety: 10/10 — korpus hostile 7 serangan (semua DITOLAK), invariant
  (dana tidak pernah kurang, kwitansi == payout, dana kekal), Slither
  tanpa HIGH/MEDIUM, fee-on-transfer ditolak, rug-pull tertutup putaran 3.
  Naik dari 9,5/10 — bukti keamanan kini paling kuat dari semua putaran.
  (Tetap BUKAN audit profesional — lihat `SECURITY.md`.)

Perkiraan total putaran 4: UX 13,5/15 + Demo 8/10 + Dokumentasi 10/10 +
Inovasi 17/20 + Technical 14,25/15 + Real-world 12,75/15 + Safety 15/15 =
**~90,5/100** (self-review, bukan skor juri; putaran 3: ~88,5/100; bedah
lapangan jujur ~78,5/100 — selisih ini adalah koreksi atas inflasi self-score
putaran 1–3, BUKAN kenaikan yang sudah pasti; skor juri yang menentukan).

Target bedah (Inovasi 14→17–18, Real-world 11→13–14): Inovasi 17/20
TERCAPAI (batas bawah target), Real-world 12,75/15 BELUM tercapai penuh
(target 13–14) karena belum ada pengguna nyata.

**Review independen Hermes putaran 4: BELUM JALAN** — kuota gratis Gemini
habis (HTTP 429, limit 20/hari) 6 Des ~23:35 WIB saat OpenCode sedang
bekerja; Hermes memakai kunci yang sama, retry ~15:00 WIB 7 Des. Skor di
atas adalah self-review; begitu Hermes jalan, hasilnya dicatat di sini dan
rubrik dikoreksi lagi bila Hermes menemukan inflasi (seperti putaran 3).

## Yang masih kurang buat posisi 1–3 (jujur, putaran 4)

1. **Deploy testnet asli** — pengungkit terbesar (+~3 poin: Demo 8→9,5,
   UX 9→9,5 lewat uji MetaMask nyata). Blokir: tQDAY belum masuk; klaim via
   browser mentok di Cloudflare Turnstile (menunggu Mad selesaikan captcha
   di browser langsung). Alternatif: faucet Discord `/faucet` (butuh akun
   Discord + role Verified) — keputusan Mad kalau jalur browser gagal.
2. **Video demo 3 menit** — naskah sudah ada (`NASKAH_VIDEO.md`); tambah
   segmen Kwitansi 30 detik; rekam setelah deploy testnet supaya
   menunjukkan angka LIVE.
3. **Repo GitHub publik** — BLOCKER suspensi akun tusk-digital-id (PREFLIGHT.md
   GAGAL, exit 1 — benar, jangan diakali). Mad memilih 5 Des 09:49 WIB:
   appeal GitHub ke support.github.com. Repo AmanBayar belum bisa dibuat
   sampai appeal berhasil atau ada keputusan lain.
4. **Pendaftaran + submit DoraHacks** — belum dilakukan; deadline
   11 Des 2026 15:00 WIB. KYC/payout USDT dan negara yang dikecualikan belum
   terverifikasi — kalau saat submit diminta KYC/identitas/rekening:
   STOP, lapor Mad dulu.

Tanpa poin 1–2, Demo mentok di 8/10 dan skor lapangan jujur tetap ~78,5–82 —
tengah lapangan, bukan 1–3. Dengan poin 1–4 jadi, perkiraan ~90–92/100 dan
bersaing untuk posisi 2 (posisi 1 butuh Aevum Pay / Aevum Clearing House
tergelincir — di luar kendali, tidak dijanjikan).

---

# KOREKSI HERMES PUTARAN 4 (7 Des 2026 ~15:15 WIB, review independen jalan)

Hermes via Gemini JALAN (kuota reset ~15:00 WIB, probe OK 15:10 WIB).
Hasil lengkap di `REVIEW-HERMES-R4.md`. Skor diri putaran 4 ~90,5/100
dinilai **sedikit inflated** — koreksi jujur menjadi **~87,0/100**.

| Kriteria | Bobot | Self R4 | Hermes R4 |
| :--- | :---: | :---: | :---: |
| UX | 15 | 13,5 | 12,5 |
| Demo | 10 | 8,0 | 7,5 |
| Dokumentasi | 10 | 10,0 | 10,0 |
| Inovasi | 20 | 17,0 | 16,0 |
| Technical | 15 | 14,25 | 14,5 |
| Real-world | 15 | 12,75 | 11,5 |
| Safety | 15 | 15,0 | 15,0 |
| **TOTAL** | **100** | **~90,5** | **~87,0** |

Kwitansi Kerja dikonfirmasi Hermes sebagai **lompatan kategori** (bukan
sekadar fitur), tapi Inovasi tetap 16/20 — bukan 17–18 — karena dasarnya
tetap escrow di kategori yang jenuh (44/169 repo). Tiga temuan baru,
semuanya diprobe penulis terhadap kode dan TERKONFIRMASI: (1) reputation
pumping MEDIUM/LOW — tidak ada minimum amount, escrow debu 1 unit bisa
mendongkrak `completed` (mitigasi sebagian sudah ada: panel web sudah
menampilkan total dibayar); (2) arbiter deadlock MEDIUM — sengketa tanpa
batas waktu putusan, dana bisa stuck selamanya kalau arbiter menghilang
(rekomendasi: dispute timeout 14 hari pasca-deadline); (3) fee arbiter
rounding ke nol LOW — milestone kecil + fee kecil = fee 0. Tidak ada
temuan Kritis/High baru; korpus hostile 7/7, invariant 4/4, dan triage
Slither tidak dibantah. Tes 53/53 terverifikasi ulang oleh penulis
(`forge test`, 7 Des 15:09 WIB).

**Skor jujur putaran 4 yang berlaku sekarang: ~87,0/100 (Hermes).**
Target naik ke 90+ tetap lewat deploy testnet + video; temuan dispute
timeout adalah satu-satunya perbaikan kode yang disarankan sebelum
submit — butuh gas Mad (perubahan kontrak = putaran 5).

---

# RUBRIK-REVIEW — AmanBayar, putaran 5 (8 Des 2026, 3 temuan Hermes R4 ditutup)

Ketiga temuan Hermes putaran 4 ditutup, 1 temuan = 1 siklus hill-climbing
(protokol fase 3). Bukti tiap skor ada di `DEMO-REPORT.md` (bagian
"Putaran 5"), `forge test` (68/68), `web-test/smoke.py` (29/29),
`SECURITY.md` (Slither diulang 16 INFO / 0 HIGH/MEDIUM), dan
`REVIEW-HERMES-R4.md` bagian 3. Skor di bawah adalah penilaian diri —
BUKAN skor juri. Baseline yang dipakai adalah **Hermes R4 ~87,0/100**,
bukan self-review putaran 4 (~90,5) yang sudah dikoreksi inflated.

- UX: 8,5/10 — panel reputasi kini menampilkan rata-rata nilai per
  kwitansi + peringatan "reputasi tipis" (< 20 tUSD8), tombol baru "Klaim
  timeout sengketa", korpus hostile di web menjadi 8 item; smoke 29/29.
  Naik tipis dari Hermes 12,5/15 → 13/15. TETAP bukan 9/10: uji MetaMask
  nyata + baca chain live di browser belum terjadi — menunggu deploy
  testnet asli.
- Demo: 7,5/10 — TETAP (angka Hermes R4): alur penuh + 3 perbaikan jalan
  di fork Aevum dengan tUSD8 asli, tapi belum di testnet asli dan belum
  ada video demo. Naik ke 9,5/10 kalau deploy testnet + video 3 menit jadi.
- Dokumentasi: 10/10 — TETAP (angka Hermes R4): 3 bagian "Keputusan
  desain" baru di README (ambang kwitansi, dispute timeout, fee round-up —
  masing-masing dengan alasan + alternatif yang ditolak), Status
  diperbarui, DEMO-REPORT + SECURITY.md + HARNESS2.md diperbarui putaran 5.
  Yang kurang hanya alamat kontrak testnet asli (belum deploy).
- Inovasi: 8/10 — TETAP (angka Hermes R4, 16/20): putaran 5 adalah
  pengerasan (hardening), bukan lompatan baru — Kwitansi Kerja tetap
  pembedanya, kategori escrow tetap jenuh. Tidak ada klaim lompatan baru.
- Technical quality: 9,5/10 — TETAP (angka Hermes R4, 14,5/15): 68/68
  tes (57 unit + 8 hostile + 2 fork + 1 invariant), 15 tes baru putaran 5,
  Slither diulang 16 INFO / 0 HIGH/MEDIUM, invariant 4/4 dengan semantik
  kwitansi yang diperbarui. Angka sama — isinya lebih kuat (3 celah
  tertutup dengan tes), tapi tidak ada kategori bukti baru.
- Real-world utility: 8/10 — naik tipis dari Hermes 11,5/15 → 12/15:
  dispute timeout membuat escrow bisa dipakai tanpa bergantung pada
  ketersediaan arbiter (skenario nyata: arbiter hilang), dan reputasi
  berbobot nilai membuat panel reputasi benar-benar bisa dipercaya klien
  berikutnya. TETAP 8/10: belum ada pengguna nyata yang mencoba.
- Safety: 10/10 — TETAP (angka Hermes R4, 15/15): korpus hostile kini
  8 skenario (arbiter menghilang tidak lagi membuat dana stuck),
  invariant 4/4, Slither tanpa HIGH/MEDIUM, fee-on-transfer ditolak,
  rug-pull tertutup putaran 3. (Tetap BUKAN audit profesional — lihat
  `SECURITY.md`.)

Perkiraan total putaran 5: UX 13/15 + Demo 7,5/10 + Dokumentasi 10/10 +
Inovasi 16/20 + Technical 14,5/15 + Real-world 12/15 + Safety 15/15 =
**~88,0/100** (self-review, bukan skor juri; Hermes R4: ~87,0/100).
Kenaikan +1,0 dari penutupan 3 temuan yang terkonfirmasi — bukan lompatan,
bukan inflasi: dua kriteria naik masing-masing +0,5 (UX, Real-world),
sisanya TETAP di angka Hermes.

**Review independen Hermes putaran 5: BELUM JALAN** — tidak ada review yang
dikarang. Kuota Gemini dipakai Hermes putaran 4 pada 7 Des 15:10 WIB;
putaran 5 dikerjakan manual tanpa OpenCode/Hermes (pelajaran putaran 4:
OpenCode hanya menyelesaikan 1 dari ~10 edit). Hermes putaran 5 bisa
dijalankan setelah kuota reset (~15:00 WIB 8 Des) untuk mengoreksi
self-review ini — seperti putaran 3 dan 4.

## Yang masih kurang buat posisi 1–3 (jujur, putaran 5)

Sama seperti putaran 4, tidak berubah:

1. **Deploy testnet asli** — pengungkit terbesar (+~3 poin: Demo 7,5→9,5,
   UX 8,5→9 lewat uji MetaMask nyata). Blokir: tQDAY belum masuk; klaim via
   browser mentok di Cloudflare Turnstile (menunggu Mad selesaikan captcha
   di browser langsung). Alternatif: faucet Discord `/faucet` (butuh akun
   Discord + role Verified) — keputusan Mad kalau jalur browser gagal.
2. **Video demo 3 menit** — naskah sudah ada (`NASKAH_VIDEO.md`); tambah
   segmen Kwitansi 30 detik; rekam setelah deploy testnet supaya
   menunjukkan angka LIVE. Naskah perlu diperbarui dengan angka putaran 5
   (68/68 tes, 8 hostile) sebelum rekam.
3. **Repo GitHub publik** — BLOCKER suspensi akun tusk-digital-id (PREFLIGHT.md
   GAGAL, exit 1 — benar, jangan diakali). Mad memilih 5 Des 09:49 WIB:
   appeal GitHub ke support.github.com. Repo AmanBayar belum bisa dibuat
   sampai appeal berhasil atau ada keputusan lain.
4. **Pendaftaran + submit DoraHacks** — belum dilakukan; deadline
   11 Des 2026 15:00 WIB. KYC/payout USDT dan negara yang dikecualikan belum
   terverifikasi — kalau saat submit diminta KYC/identitas/rekening:
   STOP, lapor Mad dulu.

Tanpa poin 1–2, Demo mentok di 7,5/10 dan skor lapangan jujur tetap
~82–85 — tengah lapangan, bukan 1–3. Dengan poin 1–4 jadi, perkiraan
~90–92/100 dan bersaing untuk posisi 2 (posisi 1 butuh Aevum Pay / Aevum
Clearing House tergelincir — di luar kendali, tidak dijanjikan).

---

# KOREKSI HERMES PUTARAN 5 (8 Des 2026 ~15:05–15:15 WIB, review independen jalan)

Hermes via Gemini JALAN (kuota reset ~15:00 WIB, tanpa 429, exit 0).
Hasil lengkap di `REVIEW-HERMES-R5.md`. Skor diri putaran 5 ~88,0/100
dinilai **FAIR** — koreksi jujur menjadi **~87,5/100** (selisih hanya 0,5;
putaran 4 selisihnya 3,5 — self-review sudah hampir tidak inflated karena
putaran 5 memakai baseline Hermes R4).

| Kriteria | Bobot | Self R5 | Hermes R5 |
| :--- | :---: | :---: | :---: |
| UX | 15 | 13,0 | 12,5 |
| Demo | 10 | 7,5 | 7,5 |
| Dokumentasi | 10 | 10,0 | 10,0 |
| Inovasi | 20 | 16,0 | 16,0 |
| Technical | 15 | 14,5 | 14,5 |
| Real-world | 15 | 12,0 | 12,0 |
| Safety | 15 | 15,0 | 15,0 |
| **TOTAL** | **100** | **~88,0** | **~87,5** |

Ketiga temuan Hermes R4 dinyatakan **TERTUTUP** dan dikonfirmasi probe
penulis terhadap kode: (1) reputation pumping — ambang 10 tUSD8 +
`avgReceiptValue` + peringatan reputasi tipis di web; (2) arbiter
deadlock — `claimDisputeTimeout` (deadline + 14 hari), pilihan desain
freelancer-klaim dinilai benar; (3) fee rounding — ceiling division,
trade-off pada milestone debu didokumentasikan dan diterima. Tidak ada
temuan Kritis/High/Medium baru; korpus hostile 8/8, invariant 4/4, dan
triage Slither tidak dibantah. Dua temuan lunak LOW baru: (a) arbiter =
alamat kontrak tidak ditolak (diselamatkan timeout, bukan stuck selamanya);
(b) griefing lewat pilihan arbiter — batas desain, bukan bug. Probe
penulis menambahkan satu LOW sejenis: freelancer = alamat kontrak juga
tidak ditolak (payout ke kontrak sendiri terkunci selamanya karena tidak
ada sweep) — satu `require` yang sama menutup keduanya; kandidat putaran 6,
bukan syarat submit. Tes 68/68 terverifikasi ulang penulis
(`forge test`, 8 Des ~15:10 WIB: 66 non-fork + 2 fork, gas cocok
DEMO-REPORT); elemen web putaran 5 terverifikasi (tombol timeout,
avgReceiptValue, peringatan reputasi tipis).

**Skor jujur putaran 5 yang berlaku sekarang: ~87,5/100 (Hermes).**
Pengungkit ke 90+ tetap sama: deploy testnet + video. Rekomendasi Hermes
untuk putaran 6 (murah, sebelum submit 11 Des): minimum milestone 1 tUSD8
di `createEscrow` + `require` freelancer/arbiter != `address(this)` +
langkah `arbitratorAccept` — butuh gas Mad (perubahan kontrak = putaran 6).

---

# RUBRIK-REVIEW — AmanBayar, putaran 6 (8 Des 2026, 2 rekomendasi Hermes R5 dikerjakan)

Dua rekomendasi kode Hermes R5 dikerjakan (minimum milestone 1 tUSD8 +
`arbitratorAccept`); rekomendasi `require` freelancer/arbiter !=
`address(this)` (LOW, probe penulis R5 §3.3) TIDAK dikerjakan di putaran
ini — tugas putaran 6 hanya 2 rekomendasi itu, dan LOW tersebut bukan
syarat submit; dicatat sebagai kandidat putaran 7 kalau ada gas. Bukti
tiap skor ada di `DEMO-REPORT.md` (bagian "Putaran 6"), `forge test`
(80/80), `web-test/smoke.py` (33/33), `SECURITY.md` (Slither diulang 17
INFO / 0 HIGH/MEDIUM), dan `REVIEW-HERMES-R5.md` §5. Skor di bawah adalah
penilaian diri — BUKAN skor juri. Baseline yang dipakai adalah **Hermes
R5 ~87,5/100**, bukan self-review putaran 5 (~88,0) yang sudah dikoreksi.

- UX: 8,5/10 — TETAP (angka Hermes R5, 12,5/15): tombol baru "Terima
  arbitrase (arbiter)" + status penerimaan arbiter di tampilan escrow +
  validasi milestone minimum 1 tUSD8 di form — tapi uji MetaMask nyata +
  baca chain live di browser belum terjadi, dan Hermes sudah dua kali
  menahan UX di angka ini selama belum ada URL live yang bisa dibuka juri.
  Tombol baru tidak mengangkat plafon itu.
- Demo: 7,5/10 — TETAP (angka Hermes R5): alur penuh + 2 perbaikan jalan
  di fork Aevum dengan tUSD8 asli, tapi belum di testnet asli dan belum
  ada video demo. Naik ke 9,5/10 kalau deploy testnet + video 3 menit jadi.
- Dokumentasi: 10/10 — TETAP (angka Hermes R5): 2 bagian "Keputusan
  desain" baru di README (milestone minimum, arbitratorAccept — masing-
  masing dengan alasan + alternatif yang ditolak), Status + flowchart +
  korpus hostile diperbarui (9 serangan), DEMO-REPORT + SECURITY.md +
  HARNESS2.md diperbarui putaran 6. Yang kurang hanya alamat kontrak
  testnet asli (belum deploy).
- Inovasi: 8/10 — TETAP (angka Hermes R5, 16/20): putaran 6 adalah
  pengerasan (hardening), bukan lompatan baru — Kwitansi Kerja tetap
  pembedanya, kategori escrow tetap jenuh. Tidak ada klaim lompatan baru.
- Technical quality: 9,5/10 — TETAP (angka Hermes R5, 14,5/15): 80/80
  tes (68 unit + 9 hostile + 2 fork + 1 invariant), 12 tes baru putaran 6,
  Slither diulang 17 INFO / 0 HIGH/MEDIUM, invariant 4/4 dengan handler
  yang kini menjangkau jalur sengketa. Angka sama — isinya lebih kuat
  (2 rekomendasi tertutup dengan tes), tapi tidak ada kategori bukti baru
  (tetap bukan audit).
- Real-world utility: 8,5/10 — naik tipis dari Hermes 12/15 → 12,5/15:
  freelancer kini bisa memeriksa `arbitratorAccepted` on-chain SEBELUM
  mulai kerja — sengketa tidak lagi ditugaskan buta ke arbiter yang tidak
  merespons, dan cerita liveness arbiter kini lengkap (cegah di awal lewat
  accept + pulih di akhir lewat timeout 14 hari). TETAP bukan 9/10: belum
  ada pengguna nyata yang mencoba.
- Safety: 10/10 — TETAP (angka Hermes R5, 15/15): korpus hostile kini
  9 skenario (sengketa ke arbiter tak-merespons ditolak + jalan keluar
  batal/refund), invariant 4/4, Slither tanpa HIGH/MEDIUM, fee-on-transfer
  ditolak, rug-pull tertutup putaran 3. (Tetap BUKAN audit profesional —
  lihat `SECURITY.md`.)

Perkiraan total putaran 6: UX 12,5/15 + Demo 7,5/10 + Dokumentasi 10/10 +
Inovasi 16/20 + Technical 14,5/15 + Real-world 12,5/15 + Safety 15/15 =
**~88,0/100** (self-review, bukan skor juri; Hermes R5: ~87,5/100).
Kenaikan +0,5 dari satu kriteria (Real-world) — bukan lompatan, bukan
inflasi: enam kriteria TETAP di angka Hermes, satu naik +0,5 dengan alasan
yang bisa dicek (flag `arbitratorAccepted` terbaca on-chain sebelum kerja).

**Review independen Hermes putaran 6: SUDAH JALAN** 9 Des ~15:05–15:10 WIB
(kuota reset, tanpa 429, exit 0) — hasil lengkap di `REVIEW-HERMES-R6.md`,
koreksi di bagian "KOREKSI HERMES PUTARAN 6" di bawah. Hermes menilai
putaran 7 sekalian.

## Yang masih kurang buat posisi 1–3 (jujur, putaran 6)

Sama seperti putaran 5, tidak berubah:

1. **Deploy testnet asli** — pengungkit terbesar (+~3 poin: Demo 7,5→9,5,
   UX 8,5→9 lewat uji MetaMask nyata). Blokir: tQDAY belum masuk; klaim via
   browser mentok di Cloudflare Turnstile (menunggu Mad selesaikan captcha
   di browser langsung). Alternatif: faucet Discord `/faucet` (butuh akun
   Discord + role Verified) — keputusan Mad kalau jalur browser gagal.
2. **Video demo 3 menit** — naskah sudah ada (`NASKAH_VIDEO.md`); tambah
   segmen Kwitansi 30 detik; rekam setelah deploy testnet supaya
   menunjukkan angka LIVE. Naskah perlu diperbarui dengan angka putaran 6
   (80/80 tes, 9 hostile) sebelum rekam.
3. **Repo GitHub publik** — BLOCKER suspensi akun tusk-digital-id (PREFLIGHT.md
   GAGAL, exit 1 — benar, jangan diakali). Mad memilih 5 Des 09:49 WIB:
   appeal GitHub ke support.github.com. UPDATE 8 Des 2026: repo publik BARU
   dibuat di akun tusk-creator — https://github.com/tusk-creator/amanbayar,
   PUBLIC, KOSONG; push commit lokal fa60221 menunggu kata Mad (PREFLIGHT.md
   BLOCKER tidak diubah putaran ini).
4. **Pendaftaran + submit DoraHacks** — belum dilakukan; deadline
   11 Des 2026 15:00 WIB. KYC/payout USDT dan negara yang dikecualikan belum
   terverifikasi — kalau saat submit diminta KYC/identitas/rekening:
   STOP, lapor Mad dulu.

Tanpa poin 1–2, Demo mentok di 7,5/10 dan skor lapangan jujur tetap
~82–85 — tengah lapangan, bukan 1–3. Dengan poin 1–4 jadi, perkiraan
~90–92/100 dan bersaing untuk posisi 2 (posisi 1 butuh Aevum Pay / Aevum
Clearing House tergelincir — di luar kendali, tidak dijanjikan).

---

# RUBRIK-REVIEW — AmanBayar, putaran 7 (8 Des 2026, 2 temuan LOW probe penulis R5 ditutup)

Dua temuan LOW probe penulis R5 §3.1 + §3.3 ditutup (freelancer/arbiter
!= address(this)); 1 siklus hill-climbing (protokol fase 3). Bukti tiap
skor ada di `DEMO-REPORT.md` (bagian "Putaran 7"), `forge test` (85/85),
`web-test/smoke.py` (33/33), `SECURITY.md` (Slither diulang 17 INFO /
0 HIGH/MEDIUM, set detektor sama dengan putaran 6), dan
`REVIEW-HERMES-R5.md` §3.1 + §3.3. Skor di bawah adalah penilaian diri —
BUKAN skor juri. Baseline yang dipakai adalah **Hermes R5 ~87,5/100**
dan self-review putaran 6 (~88,0/100).

- UX: 8,5/10 — TETAP (angka Hermes R5, 12,5/15): tidak ada perubahan web
  kecuali daftar korpus hostile di bagian 7 kini 10 item — bukan kenaikan
  UX. Uji MetaMask nyata + baca chain live di browser belum terjadi —
  menunggu deploy testnet asli.
- Demo: 7,5/10 — TETAP (angka Hermes R5): alur penuh + penjaga baru jalan
  di fork Aevum dengan tUSD8 asli, tapi belum di testnet asli dan belum
  ada video demo. Naik ke 9,5/10 kalau deploy testnet + video 3 menit jadi.
- Dokumentasi: 10/10 — TETAP (angka Hermes R5): 1 bagian "Keputusan
  desain" baru di README (freelancer/arbiter bukan alamat kontrak —
  alasan + alternatif yang ditolak + catatan token = address(this) aman
  tanpa require), Status + roadmap + daftar korpus diperbarui, DEMO-REPORT
  + SECURITY.md + HARNESS2.md diperbarui putaran 7. Yang kurang hanya
  alamat kontrak testnet asli (belum deploy).
- Inovasi: 8/10 — TETAP (angka Hermes R5, 16/20): putaran 7 adalah
  pengerasan (hardening) LOW, bukan lompatan baru — Kwitansi Kerja tetap
  pembedanya, kategori escrow tetap jenuh. Tidak ada klaim lompatan baru.
- Technical quality: 9,5/10 — TETAP (angka Hermes R5, 14,5/15): 85/85
  tes (72 unit + 10 hostile + 2 fork + 1 invariant), 5 tes baru putaran 7,
  Slither diulang 17 INFO / 0 HIGH/MEDIUM (set detektor sama, tidak ada
  temuan baru), invariant 4/4. Angka sama — isinya sedikit lebih kuat
  (2 celah LOW tertutup dengan tes), tapi tidak ada kategori bukti baru
  (tetap bukan audit).
- Real-world utility: 8,5/10 — TETAP (angka putaran 6, 12,5/15): penjaga
  baru mencegah satu kesalahan isi alamat oleh klien, tapi tidak mengubah
  nilai guna untuk freelancer/klien berikutnya — belum ada pengguna nyata
  yang mencoba.
- Safety: 10/10 — TETAP (angka Hermes R5, 15/15): korpus hostile kini
  10 skenario (pihak = kontrak ditolak di create), invariant 4/4, Slither
  tanpa HIGH/MEDIUM, fee-on-transfer ditolak, rug-pull tertutup putaran 3.
  (Tetap BUKAN audit profesional — lihat `SECURITY.md`.)

Perkiraan total putaran 7: UX 12,5/15 + Demo 7,5/10 + Dokumentasi 10/10 +
Inovasi 16/20 + Technical 14,5/15 + Real-world 12,5/15 + Safety 15/15 =
**~88,0/100** (self-review, bukan skor juri; Hermes R5: ~87,5/100;
putaran 6: ~88,0/100). **TIDAK ADA KENAIKAN** — putaran 7 adalah siklus
pengerasan, bukan siklus skor: tidak satu pun kriteria naik, dan itu
dicatat jujur di sini. Satu-satunya pengungkit ke 90+ tetap deploy
testnet + video (blokir Mad).

**Review independen Hermes putaran 6: SUDAH JALAN** 9 Des ~15:05–15:10 WIB
(kuota reset, tanpa 429, exit 0) — hasil lengkap di `REVIEW-HERMES-R6.md`,
koreksi di bagian "KOREKSI HERMES PUTARAN 6" di bawah; putaran 7 dinilai
sekalian, seperti direncanakan.

## Yang masih kurang buat posisi 1–3 (jujur, putaran 7)

Sama seperti putaran 6, tidak berubah:

1. **Deploy testnet asli** — pengungkit terbesar (+~3 poin: Demo 7,5→9,5,
   UX 8,5→9 lewat uji MetaMask nyata). Blokir: tQDAY belum masuk; klaim via
   browser mentok di Cloudflare Turnstile (menunggu Mad selesaikan captcha
   di browser langsung). Alternatif: faucet Discord `/faucet` (butuh akun
   Discord + role Verified) — keputusan Mad kalau jalur browser gagal.
2. **Video demo 3 menit** — naskah sudah ada (`NASKAH_VIDEO.md`); tambah
   segmen Kwitansi 30 detik; rekam setelah deploy testnet supaya
   menunjukkan angka LIVE. Naskah perlu diperbarui dengan angka putaran 7
   (85/85 tes, 10 hostile) sebelum rekam.
3. **Repo GitHub publik** — BLOCKER suspensi akun tusk-digital-id (PREFLIGHT.md
   GAGAL, exit 1 — benar, jangan diakali). Mad memilih 5 Des 09:49 WIB:
   appeal GitHub ke support.github.com. UPDATE 8 Des 2026: repo publik BARU
   dibuat di akun tusk-creator — https://github.com/tusk-creator/amanbayar,
   PUBLIC, KOSONG; push commit lokal fa60221 menunggu kata Mad (PREFLIGHT.md
   BLOCKER tidak diubah putaran ini — putaran 7 belum di-commit ke repo
   lokal, menunggu kata Mad soal push).
4. **Pendaftaran + submit DoraHacks** — belum dilakukan; deadline
   11 Des 2026 15:00 WIB. KYC/payout USDT dan negara yang dikecualikan belum
   terverifikasi — kalau saat submit diminta KYC/identitas/rekening:
   STOP, lapor Mad dulu.

Tanpa poin 1–2, Demo mentok di 7,5/10 dan skor lapangan jujur tetap
~82–85 — tengah lapangan, bukan 1–3. Dengan poin 1–4 jadi, perkiraan
~90–92/100 dan bersaing untuk posisi 2 (posisi 1 butuh Aevum Pay / Aevum
Clearing House tergelincir — di luar kendali, tidak dijanjikan).


---

# KOREKSI HERMES PUTARAN 6 (9 Des 2026 ~15:05–15:15 WIB, review independen jalan)

Hermes via Gemini JALAN (kuota reset ~15:00 WIB, tanpa 429, exit 0;
log mentah: `/tmp/hermes-r6-aevum.log`). Hasil lengkap di
`REVIEW-HERMES-R6.md` (+ §5 verifikasi klaim oleh penulis). Skor diri
putaran 6/7 ~88,0/100 dinilai **FAIR** — **tidak ada koreksi skor**
(selisih 0,0; putaran 5 selisihnya 0,5, putaran 4 selisihnya 3,5 —
self-review kini hampir tidak inflated karena memakai baseline Hermes
sebagai jangkar).

| Kriteria | Bobot | Self R6/R7 | Hermes R6 |
| :--- | :---: | :---: | :---: |
| UX | 15 | 12,5 | 12,5 |
| Demo | 10 | 7,5 | 7,5 |
| Dokumentasi | 10 | 10,0 | 10,0 |
| Inovasi | 20 | 16,0 | 16,0 |
| Technical | 15 | 14,5 | 14,5 |
| Real-world | 15 | 12,5 | 12,5 |
| Safety | 15 | 15,0 | 15,0 |
| **TOTAL** | **100** | **~88,0** | **~88,0** |

Kedua rekomendasi Hermes R5 dinyatakan **TERTUTUP** dan dikonfirmasi probe
penulis terhadap kode + eksekusi: (1) minimum milestone 1 tUSD8 —
`MIN_MILESTONE_AMOUNT` (baris 146) + gate di `createEscrow` (baris 228);
(2) `arbitratorAccept` — `acceptArbitration` (baris 288) + gate di
`raiseDispute` (baris 384) DAN `resolveDispute` (baris 402). Putaran 7
juga dinilai: `require` freelancer/arbiter != `address(this)` (baris
218–219) benar menutup jalur dana terkunci selamanya, tanpa efek samping.
Tidak ada temuan Kritis/High/Medium baru; korpus hostile 10/10, invariant
4/4, dan triage Slither (17 INFO) tidak dibantah. Tes 85/85 terverifikasi
ulang penulis (`forge test`, 9 Des ~15:06 WIB: gas fork 760.629 /
579.315 cocok DEMO-REPORT). Satu rekomendasi baru Hermes (opsional, bukan
temuan): halaman/view "Freelancer Profile" khusus Kwitansi Kerja di web —
butuh gas Mad, bukan syarat submit.

**Skor jujur putaran 6/7 yang berlaku sekarang: ~88,0/100 (Hermes).**
Pengungkit ke 90+ tetap sama: deploy testnet + video (blokir Mad).

---

# RUBRIK-REVIEW — AmanBayar, putaran 8 (10 Des 2026, halaman Freelancer Profile)

Rekomendasi opsional Hermes putaran 6 §4.3 (bukan temuan, bukan syarat
submit) — dikerjakan setelah gas Mad 10 Des 06:44 WIB. Satu siklus
hill-climbing, protokol fase 3. Perubahan HANYA web: view "Profil
Freelancer" (bagian 8) yang hanya berisi Kwitansi Kerja — daftar kwitansi
satu per satu dari event `WorkReceipt` on-chain + ringkasan reputasi
(jumlah kwitansi, total dibayar, rata-rata nilai per kwitansi, peringatan
"reputasi tipis" < 20 tUSD8). Kontrak TIDAK berubah (tidak ada perubahan
Solidity putaran ini). Bukti tiap skor ada di `DEMO-REPORT.md` (bagian
"Putaran 8"), `forge test` (85/85 — tetap, tanpa perubahan), dan
`web-test/smoke.py` (38/38). Skor di bawah adalah penilaian diri —
BUKAN skor juri. Baseline yang dipakai adalah **Hermes R6 ~88,0/100**.

- UX: 8,5/10 — TETAP (angka Hermes R6, 12,5/15): bagian 8 memberi klien
  cara memeriksa tiap bukti reputasi, bukan cuma angka total — tapi
  plafon Hermes tetap tertahan: belum ada URL live / uji MetaMask nyata,
  dan daftar kwitansi hanya bisa diisi data nyata setelah deploy testnet
  (di fork lokal/sandbox, RPC tidak terjangkau sehingga view hanya
  menunjukkan pesan gagal baca yang jelas). View baru tidak mengangkat
  plafon itu.
- Demo: 7,5/10 — TETAP (angka Hermes R6): tidak ada demo baru — alur
  tetap fork tUSD8, belum testnet asli, belum ada video demo.
- Dokumentasi: 10/10 — TETAP (angka Hermes R6): README + DEMO-REPORT +
  HARNESS2.md diperbarui putaran 8 (bagian 8 didokumentasikan, termasuk
  alasan query event + ambang peringatan 20 tUSD8). Yang kurang hanya
  alamat kontrak testnet asli (belum deploy).
- Inovasi: 8/10 — TETAP (angka Hermes R6, 16/20): view baru adalah
  penyajian ulang Kwitansi Kerja yang sudah ada, bukan lompatan baru —
  narasi "mesin reputasi" diperkuat, mekanismenya sama.
- Technical quality: 9,5/10 — TETAP (angka Hermes R6, 14,5/15): forge
  85/85 (72 unit + 10 hostile + 2 fork + 1 invariant) diulang dan TETAP
  SAMA — gas fork 760.629 / 579.315 identik putaran 7, membuktikan kontrak
  tidak tersentuh. Smoke 38/38 (5 cek baru bagian 8). Tidak ada kategori
  bukti baru.
- Real-world utility: 8,5/10 — TETAP (angka Hermes R6, 12,5/15): daftar
  kwitansi per-baris membuat reputasi benar-benar bisa diperiksa klien
  berikutnya — tapi nilainya baru terwujud kalau ada kwitansi nyata
  (butuh deploy + pengguna), jadi tidak ada kenaikan.
- Safety: 10/10 — TETAP (angka Hermes R6, 15/15): view hanya baca
  (read-only, tanpa wallet), tidak ada jalur dana baru, korpus hostile
  tetap 10/10, invariant 4/4, Slither tidak perlu diulang (kontrak
  tidak berubah).

Perkiraan total putaran 8: UX 12,5/15 + Demo 7,5/10 + Dokumentasi 10/10 +
Inovasi 16/20 + Technical 14,5/15 + Real-world 12,5/15 + Safety 15/15 =
**~88,0/100** (self-review, bukan skor juri; Hermes R6: ~88,0/100;
putaran 7: ~88,0/100). **TIDAK ADA KENAIKAN** — putaran 8 adalah siklus
penyajian (view baru atas mekanisme yang sudah ada), bukan siklus skor:
tujuh kriteria TETAP di angka Hermes. Ini jujur dan sesuai prediksi
tugas: halaman web saja tidak menaikkan skor.

**Review independen Hermes putaran 7: DIJADWALKAN** 10 Des ~15:05 WIB
(cron `hermes-review-r7-aevum`) — akan menilai putaran 8 sekalian; tidak
ada review yang dikarang. Kuota Gemini tidak dipakai sama sekali di
putaran ini — semua dikerjakan manual, jadi tidak ada 429 yang perlu
dicatat.

## Yang masih kurang buat posisi 1–3 (jujur, putaran 8)

Sama seperti putaran 6/7, tidak berubah:

1. **Deploy testnet asli** — pengungkit terbesar (+~3 poin: Demo 7,5→9,5,
   UX 8,5→9 lewat uji MetaMask nyata). Blokir: tQDAY belum masuk; klaim via
   browser mentok di Cloudflare Turnstile (menunggu Mad selesaikan captcha
   di browser langsung). Alternatif: faucet Discord `/faucet` (butuh akun
   Discord + role Verified) — keputusan Mad kalau jalur browser gagal.
2. **Video demo 3 menit** — naskah sudah ada (`NASKAH_VIDEO.md`); tambah
   segmen Kwitansi 30 detik; rekam setelah deploy testnet supaya
   menunjukkan angka LIVE. Naskah perlu diperbarui dengan angka putaran 8
   (85/85 tes, 10 hostile, view Profil Freelancer) sebelum rekam.
3. **Repo GitHub publik** — BLOCKER suspensi akun tusk-digital-id (PREFLIGHT.md
   GAGAL, exit 1 — benar, jangan diakali). Mad memilih 5 Des 09:49 WIB:
   appeal GitHub ke support.github.com. UPDATE 8 Des 2026: repo publik BARU
   dibuat di akun tusk-creator — https://github.com/tusk-creator/amanbayar,
   PUBLIC, KOSONG; push commit lokal fa60221 menunggu kata Mad (PREFLIGHT.md
   BLOCKER tidak diubah putaran ini).
4. **Pendaftaran + submit DoraHacks** — belum dilakukan; deadline
   11 Des 2026 15:00 WIB. KYC/payout USDT dan negara yang dikecualikan belum
   terverifikasi — kalau saat submit diminta KYC/identitas/rekening:
   STOP, lapor Mad dulu.

Tanpa poin 1–2, Demo mentok di 7,5/10 dan skor lapangan jujur tetap
~82–85 — tengah lapangan, bukan 1–3. Dengan poin 1–4 jadi, perkiraan
~90–92/100 dan bersaing untuk posisi 2 (posisi 1 butuh Aevum Pay / Aevum
Clearing House tergelincir — di luar kendali, tidak dijanjikan).
