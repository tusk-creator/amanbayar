# REVIEW HERMES PUTARAN 5 — AmanBayar (Aevum Builder Challenge #1)

Tanggal: 8 Des 2026, ~15:05–15:15 WIB. Jalur: Hermes via Gemini
(`run_hermes_gemini.sh`, kuota gratis reset ~15:00 WIB — review jalan
tanpa 429, exit 0; log mentah: `/tmp/hermes-r5-aevum.log`).
REVIEW SAJA — tidak ada kode entry yang diubah, BLOCKER GitHub di
PREFLIGHT.md TIDAK diubah, tidak ada deploy/daftar/submit.

Yang direview Hermes: `src/AmanBayar.sol`, `test/AmanBayar.t.sol`,
`test/Hostile.t.sol`, `test/AmanBayarInvariant.t.sol`, `test/ForkDemo.t.sol`,
`web/index.html`, `README.md`, `DEMO-REPORT.md`, `SECURITY.md`,
`SECURITY-slither-raw-r5.txt`, `rubrik-aevum.md` (bagian putaran 5),
`REVIEW-HERMES-R4.md`, `BEDAH-JUARA-R4.md`.

## 1. Skor Hermes vs self-review putaran 5

Skor diri ~88,0/100 dinilai **FAIR** — selisih hanya 0,5 poin (putaran 4
selisihnya 3,5 poin). Self-review putaran 5 sudah memakai baseline Hermes
R4, jadi inflasinya hampir hilang.

| Kriteria | Bobot | Self R5 | Hermes R5 | Alasan Hermes |
| :--- | :---: | :---: | :---: | :--- |
| UX & Presentation | 15 | 13,0 | 12,5 | UI kaya fitur (aksi dinamis, peringatan reputasi), tapi tanpa URL live nilainya tertahan — sama seperti R4. |
| Demo | 10 | 7,5 | 7,5 | Belum ada deploy testnet asli dan belum ada video; bukti fork tetap kelas-dua. |
| Documentation | 10 | 10,0 | 10,0 | Luar biasa lengkap; Bedah Juara + Kwitansi Kerja menunjukkan riset kompetitor yang sangat dalam. |
| Innovation | 20 | 16,0 | 16,0 | Kwitansi Kerja lompatan nyata, tapi dasarnya tetap escrow milestone di kategori jenuh (44/169 repo). |
| Technical Quality | 15 | 14,5 | 14,5 | Sangat solid. 68 tes, invariant campaign, korpus hostile, safe-transfer idiomatik, guard fee-on-transfer. |
| Real-world Utility | 15 | 12,0 | 12,0 | Timeout arbiter + reputasi berbobot nilai membuat ini alat B2B yang viable; belum ada model monetisasi di level protokol. |
| Safety & Trust | 15 | 15,0 | 15,0 | Kriteria terkuat. Rug-pull tertutup, 8 skenario hostile, 4 invariant. |
| **TOTAL** | **100** | **~88,0** | **~87,5** | Kompetitif, solid di wilayah Top 5. |

Koreksi rubrik: skor jujur putaran 5 menjadi **~87,5/100** (bukan 88,0).
Satu-satunya koreksi ada di UX (−0,5): Hermes menilai panel reputasi +
tombol timeout belum cukup menaikkan UX dari 12,5/15 selama belum ada
URL live yang bisa dibuka juri. Pola berulang tiga putaran: Demo dan UX
konsisten tertahan oleh satu sebab yang sama — belum ada deploy testnet asli.

## 2. Apakah 3 temuan putaran 4 benar-benar tertutup?

Ketiganya **TERTUTUP** menurut Hermes — dan probe penulis terhadap kode
mengonfirmasi ketiganya.

### 2.1 Reputation pumping — TERTUTUP
- Mekanisme: `MIN_RECEIPT_AMOUNT = 10_000000` (10 tUSD8,
  `src/AmanBayar.sol:120`); `_recordReceipt` (baris 450–462) melewati
  milestone `< MIN_RECEIPT_AMOUNT` — tidak ada penghitung, tidak ada event.
- Biaya memompa 100 kwitansi naik dari hampir nol menjadi 1.000 tUSD8
  modal. Lapis kedua: `avgReceiptValue` (baris 432) + peringatan
  "reputasi tipis" di web (`web/index.html:298–299`, rata-rata < 20 tUSD8).
- Sisa: pumping MASIH mungkin secara teori (bayar 10 tUSD8 per kwitansi) —
  tapi bukan lagi gratis, dan rata-rata nilai yang rendah terlihat jelas
  di panel. Hermes menilai ini cukup; tidak ada rekomendasi menaikkan ambang.

### 2.2 Arbiter deadlock — TERTUTUP
- Mekanisme: `claimDisputeTimeout` (baris 297) — freelancer klaim penuh
  tanpa fee kalau KEDUA syarat terpenuhi: deadline lewat (baris 307) DAN
  >= 14 hari sejak sengketa dibuka (baris 308–310).
- Pilihan desain (freelancer yang klaim, bukan refund) dinilai Hermes
  **benar**: mempertahankan default "bayar pekerja" dan menutup griefing
  sebaliknya (klien menunjuk arbiter kawan yang diam lalu mendapat refund).
- Sisa yang dicatat Hermes: freelancer tetap harus menunggu sampai 14 hari
  + deadline — itu harga dari timeout, bukan lubang baru.

### 2.3 Fee arbiter rounding ke nol — TERTUTUP
- Mekanisme: `_arbitratorFee` (baris 476) memakai ceiling division
  `(amount * bps + 9999) / 10000` — fee >= 1 unit kapan pun feeBps > 0.
- Trade-off yang didokumentasikan Hermes terima: pada milestone debu
  (1 unit @ 10%) fee bisa memakan seluruh milestone — tapi itu justru
  satu alasan lagi memakai milestone >= 10 tUSD8 (lihat README).

## 3. Temuan keamanan BARU putaran 5

Tidak ada temuan Kritis/High/Medium baru. Dua temuan "lunak" LOW dari
Hermes, keduanya diprobe penulis terhadap kode:

### 3.1 Arbiter = kontrak itu sendiri — LOW (baru)
- Bukti: `createEscrow` memeriksa arbiter bukan nol, bukan klien, bukan
  freelancer (`src/AmanBayar.sol:178–186`) — tapi TIDAK memeriksa
  arbiter != `address(this)`.
- Reproduksi: klien salah isi arbiter = alamat kontrak AmanBayar →
  `resolveDispute` tidak pernah bisa dipanggil (kontrak tidak punya
  fungsi itu) → sengketa hanya bisa selesai lewat `claimDisputeTimeout`
  setelah deadline + 14 hari.
- Probe penulis (8 Des 15:20 WIB): **TERKONFIRMASI dari kode.**
  Dampak terbatas: dana TIDAK stuck selamanya (timeout menyelamatkan),
  dan ini kesalahan klien sendiri saat mengisi alamat — bukan serangan
  pihak luar. Perbaikan murah: satu `require` di `createEscrow`
  (arbiter != address(this)). Bukan BLOCKER submit.

### 3.2 Griefing lewat pilihan arbiter — LOW, batas desain (dikenal)
- Bukti: kontrak mencegah arbiter = alamat yang sama dengan klien, tapi
  tidak bisa mencegah kolusi sosial (klien menunjuk arbiter yang ia
  kendalikan lewat alamat berbeda).
- Probe penulis: **TERKONFIRMASI sebagai batas desain, bukan bug.**
  Pertahanan yang ada adalah timeout 14 hari (freelancer akhirnya dibayar
  penuh) + arbiter dipilih kedua pihak di awal. Tidak ada perbaikan
  on-chain yang menutup ini tanpa mengubah model trust — Hermes sendiri
  hanya mencatatnya, bukan menuntut perbaikan.

### 3.3 Catatan probe penulis (tambahan, di luar Hermes) — LOW
- Celah sejenis yang TIDAK disebut Hermes: `freelancer` juga tidak
  diperiksa terhadap `address(this)` (baris 178–186). Kalau klien salah
  isi freelancer = alamat kontrak, payout `releaseMilestone` /
  `claimExpired` mentransfer ke kontrak itu sendiri — `totalLocked`
  turun, token tertinggal di saldo kontrak, dan TIDAK ADA fungsi sweep /
  fallback (`grep fallback|receive|sweep|withdraw`: tidak ada) untuk
  mengeluarkannya. Dana itu terkunci selamanya.
- Dampak tetap LOW: butuh kesalahan klien sendiri, terlihat di chain,
  dan satu `require` yang sama (`freelancer != address(this)`) menutupnya
  bersama temuan 3.1. Token = `address(this)` AMAN: call transfer ke
  kontrak tanpa fallback gagal → `createEscrow` revert.
- Rekomendasi: kalau ada putaran 6, tambahkan kedua `require` itu
  (arbiter + freelancer != address(this)) + 2 tes — murah, 0 risiko
  regresi. Bukan syarat submit.

### Yang TIDAK ditemukan Hermes (dan dikonfirmasi probe)
- Reentrancy: semua fungsi pengubah state memakai `nonReentrant` dan
  mengubah status milestone menjadi Released/Refunded SEBELUM transfer
  (checks-effects-interactions) — benar.
- `cancelEscrow` parsial: escrow baru ditandai dibatalkan kalau tidak ada
  lagi milestone Disputed (baris 385) — arbiter tetap bisa menyelesaikan
  sengketa terbuka. Benar.
- Integritas kwitansi: `_recordReceipt` internal, dipanggil di 4 tempat
  (baris 256, 279, 314, 344) selalu SETELAH transfer sukses; tidak ada
  jalur menaikkan `completed` tanpa transfer >= 10 tUSD8. Benar.
- Triage Slither 16 INFO di `SECURITY.md` tidak dibantah Hermes.
- Korpus hostile 8/8 dan invariant 4/4 tidak dibantah.

## 4. Verifikasi klaim file (oleh penulis, 8 Des ~15:10 WIB)

- Tes 68/68: **TERVERIFIKASI.** Penulis menjalankan `forge test`
  8 Des ~15:10 WIB: **66 tes non-fork lolos** (57 unit + 8 hostile +
  1 invariant) + **2 tes fork lolos** (`testForkFullFlowWithRealTUSD8`
  gas 760.379, `testForkDisputeWithRealTUSD8` gas 528.106 — cocok dengan
  DEMO-REPORT). Total 68/68, 0 gagal.
- Web putaran 5: **TERVERIFIKASI.** `web/index.html` punya tombol
  `#timeoutDispute` (baris 88, 316), teks ambang 10 tUSD8 (baris 108),
  `avgReceiptValue` (baris 154, 294, 303) dan peringatan reputasi tipis
  (baris 299). Hitungan grep: 57 `function test` di AmanBayar.t.sol +
  8 di Hostile.t.sol + 4 `invariant_` (dihitung Foundry sebagai 1 suite).
- Catatan Hermes soal nomor baris: nomor yang dikutip Hermes (mis. 120,
  297, 450, 476) cocok dengan file yang dibaca penulis.

## 5. Tiga rekomendasi Hermes paling berdampak (sebelum submit 11 Des 15:00 WIB)

1. **Deploy ke testnet asli (wajib, URGENT).** Entry selesai secara teknis
   tapi "tidak terlihat" di chain. Deploy ke 44005, verifikasi di explorer,
   update alamat di web + README — selisih ~87,5 ke ~91. Blokir tetap:
   tQDAY (captcha Turnstile menunggu Mad) + repo GitHub (appeal menunggu
   Mad). Bukan pekerjaan kode — pekerjaan Mad.
2. **Minimum milestone saat create.** Reputasi sudah dilindungi ambang
   10 tUSD8, tapi kontrak masih bisa di-spam 20 milestone 1 unit.
   `MIN_MILESTONE_AMOUNT = 1 tUSD8` di `createEscrow` (baris 194) mencegah
   spam storage/event. Murah — kandidat putaran 6 bersama `require`
   address(this) di atas.
3. **Langkah terima arbiter (`arbitratorAccept`).** Arbiter saat ini
   ditunjuk tanpa persetujuannya. Fungsi terima seperti `freelancerAccept`
   memastikan arbiter sadar dan aktif sebelum freelancer mulai kerja —
   mengurangi kemungkinan deadlock sejak awal.

## 6. Yang TIDAK dilakukan

- Tidak ada kode entry yang diubah (review saja, sesuai tugas).
- BLOCKER suspensi GitHub di PREFLIGHT.md tidak diubah; tidak ada
  deploy/daftar/submit.
- Skor rubrik dikoreksi di `rubrik-aevum.md` (bagian "KOREKSI HERMES
  PUTARAN 5", ~88,0 → ~87,5); siklus HARNESS2 dicatat di `HARNESS2.md`
  (Siklus 6).
