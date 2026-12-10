# REVIEW HERMES PUTARAN 4 — AmanBayar (Aevum Builder Challenge #1)

Tanggal: 7 Des 2026, ~15:10–15:20 WIB. Jalur: Hermes via Gemini
(`run_hermes_gemini.sh`, kuota gratis reset ~15:00 WIB — probe "OK HERMES"
berhasil 15:10 WIB, review jalan 15:11–15:15 WIB, exit 0, tanpa 429).
REVIEW SAJA — tidak ada kode entry yang diubah, BLOCKER GitHub di
PREFLIGHT.md TIDAK diubah, tidak ada deploy/daftar/submit.

Yang direview Hermes: `src/AmanBayar.sol`, `test/AmanBayar.t.sol`,
`test/Hostile.t.sol`, `test/AmanBayarInvariant.t.sol`, `test/ForkDemo.t.sol`,
`web/index.html`, `README.md`, `DEMO-REPORT.md`, `SECURITY.md`,
`rubrik-aevum.md`, `BEDAH-JUARA-R4.md`.

## 1. Skor Hermes vs self-review putaran 4

Skor diri ~90,5/100 dinilai **sedikit INFLATED** — selisih 3,5 poin.

| Kriteria | Bobot | Self R4 | Hermes R4 | Alasan Hermes |
| :--- | :---: | :---: | :---: | :--- |
| UX & Presentation | 15 | 13,5 | 12,5 | Panel reputasi & hostile bagus, tapi web masih satu halaman statis; tanpa URL live testnet, juri sulit menilai "onboarding cepat". |
| Demo | 10 | 8,0 | 7,5 | Bukti fork lokal (Anvil) adalah bukti kelas-dua; juri butuh link explorer testnet asli (44005) untuk verifikasi tanpa setup sendiri. |
| Documentation | 10 | 10,0 | 10,0 | Luar biasa lengkap. README turnkey, SECURITY.md jujur, BEDAH-JUARA menunjukkan riset kompetitor yang sangat dalam. |
| Innovation | 20 | 17,0 | 16,0 | Escrow adalah kategori jenuh (44/169 repo). Kwitansi Kerja pembeda nyata, tapi dasarnya tetap escrow milestone — 17 terlalu tinggi untuk kategori ini. |
| Technical Quality | 15 | 14,25 | 14,5 | Sangat solid. Slither 0 HIGH/MEDIUM, 53 tes, invariant campaign, helper safe-transfer manual tanpa library adalah "senior-move". |
| Real-world Utility | 15 | 12,75 | 11,5 | Belum ada model bisnis (fee arbiter 0–10% tidak masuk ke protokol) dan belum ada roadmap skalabilitas ke mainnet yang konkret. |
| Safety & Trust | 15 | 15,0 | 15,0 | Korpus hostile 7/7 + invariant 4/4 memberi jaminan keamanan jauh di atas rata-rata peserta hackathon. |
| **TOTAL** | **100** | **~90,5** | **~87,0** | Proyek Top 5, tapi butuh deploy testnet untuk menyentuh angka 90+. |

Koreksi rubrik: skor jujur putaran 4 menjadi **~87,0/100** (bukan 90,5).
Perubahan terbesar vs self-review ada di Real-world (−1,25) dan Inovasi
(−1,0) — dua kriteria yang sama yang sudah dikoreksi bedah juara R4
(78,5) dari self-review putaran 3. Pola berulang: self-review konsisten
melebih-lebihkan Inovasi dan Real-world; Demo dan UX konsisten tertahan
oleh satu sebab yang sama — belum ada deploy testnet asli.

## 2. Apakah Kwitansi Kerja benar-benar lompatan?

**Ya — lompatan kategori, bukan sekadar fitur** (Hermes setuju dengan
bedah juara R4). Alasan: dari 44 repo escrow di Aevum, semuanya fokus
pada "keamanan dana" (brankas). AmanBayar lewat Kwitansi Kerja mengubah
escrow menjadi "mesin reputasi". Aevum Pay (netting/invoice), ACH
(netting), dan Brake (cancel-primitive) fokus pada efisiensi transaksi;
AmanBayar fokus pada identitas profesional (reputasi portabel).
Verifikasi dari kode: `_recordReceipt` menulis ke storage `workStats`
yang permanen dan hanya bisa ditulis saat dana benar-benar pindah —
tidak bisa dimanipulasi dari luar kontrak. Hermes menyebutnya primitif
"Social Graph" untuk pasar kerja di Aevum.

Catatan jujur (dari Hermes + bedah): lompatan ini tetap dibangun di atas
kategori escrow yang jenuh, jadi Inovasi 16/20 — bukan 17–18/20 seperti
target bedah. Nilai penuh lompatan baru terbukti kalau ada pengguna nyata
yang memakai reputasi itu (belum ada).

## 3. Temuan keamanan BARU (belum ada di putaran 1–3)

### 3.1 Manipulasi reputasi (reputation pumping) — MEDIUM/LOW
- Bukti: `createEscrow` tidak punya batas minimum `amounts[i]` selain
  `> 0` (`src/AmanBayar.sol:173`).
- Reproduksi: satu orang mengendalikan dua alamat (klien + freelancer),
  membuat banyak escrow berisi 20 milestone masing-masing 1 unit tUSD8
  (debu, 0,000001 tUSD8), lalu merilis semuanya instan.
- Dampak: `workStats.completed` naik drastis (mis. 2.000 milestone
  selesai) dengan modal hampir nol — hanya biaya gas — menipu klien baru
  yang membaca panel reputasi bagian 6.
- Probe penulis (7 Des 15:20 WIB): **TERKONFIRMASI dari kode.** Mitigasi
  yang sudah ada sebagian: panel web bagian 6 SUDAH menampilkan
  "Total dibayar" (`web/index.html:291`) di samping jumlah milestone —
  jadi klien yang teliti bisa melihat volume debu. Yang belum: tidak ada
  penanda rata-rata nilai per milestone dan tidak ada minimum amount di
  kontrak. Tingkat Medium/Low dinilai wajar: serangan butuh gas per
  escrow dan jejaknya terlihat di chain (semua escrow dari klien yang
  sama, semua 1 unit).

### 3.2 Arbiter deadlock (griefing) — MEDIUM
- Bukti: sengketa yang dibuka (`raiseDispute`) mengunci dana di status
  `Disputed`; `resolveDispute` hanya bisa dipanggil arbiter
  (`src/AmanBayar.sol:277`) dan **tidak ada batas waktu** bagi arbiter
  untuk memutus.
- Reproduksi: arbiter menghilang / tidak mau memutus → dana milestone
  yang disengketakan terkunci selamanya; `cancelEscrow` pun tidak bisa
  mengembalikannya (milestone Disputed sengaja dilewati cancel).
- Dampak: dana stuck total tanpa jalur "emergency timeout".
- Probe penulis (7 Des 15:20 WIB): **TERKONFIRMASI dari kode.**
  Nuansa: arbiter dipilih sendiri oleh kedua pihak saat create, jadi ini
  sebagian asumsi trust yang disadari — tapi timeout tetap perbaikan
  nyata (Hermes mengusulkan: kalau arbiter tidak memutus dalam 14 hari
  setelah deadline, freelancer bisa `claimExpired` atau klien bisa
  refund). Ini temuan paling berdampak dari review ini.

### 3.3 Fee arbiter rounding ke nol — LOW
- Bukti: `fee = (m.amount * e.arbitratorFeeBps) / 10000`
  (`src/AmanBayar.sol:283`) — pembagian bulat ke bawah.
- Reproduksi: milestone 500 unit dengan fee 10 bps (0,1%) → fee
  `5000 / 10000 = 0`.
- Dampak: arbiter tidak mendapat insentif untuk sengketa nilai kecil.
- Probe penulis (7 Des 15:20 WIB): **TERKONFIRMASI dari kode.**
  Dampak terbatas (hanya sengketa kecil + fee kecil), tapi murah
  diperbaiki (mis. minimum fee 1 unit atau tolak fee yang membulat ke
  nol saat create kalau fee > 0).

### Yang TIDAK ditemukan Hermes
- Korpus hostile 7/7 dinilai benar-benar menutup serangan standar
  (rug-pull, front-run dispute, fee-on-transfer, rilis ganda, klaim
  prematur, arbiter = pihak, token tanpa return bool).
- Invariant 4/4 dinilai cukup untuk jaminan dana (tidak pernah kurang,
  kwitansi == payout, dana kekal).
- Triage Slither di `SECURITY.md` tidak dibantah Hermes.
- Tidak ada temuan Kritis atau High baru.

## 4. Verifikasi klaim file (oleh Hermes + probe penulis)

- Tes 53/53: **TERVERIFIKASI.** Penulis menjalankan `forge test`
  7 Des 15:09 WIB: **53 tests passed, 0 failed** (43 unit + 7 hostile +
  2 fork tUSD8 asli + 1 invariant), termasuk gas fork
  `testForkFullFlowWithRealTUSD8` 760.132 (cocok dengan DEMO-REPORT).
  Catatan Hermes: grep menemukan 52 `function test` + 4 `invariant_` —
  hitungan forge (53) yang benar, karena 4 fungsi invariant dihitung
  sebagai 1 suite invariant oleh Foundry. Klaim 53/53 di DEMO-REPORT
  sudah tepat.
- Web UI: **TERVERIFIKASI.** `web/index.html` punya Bagian 6 "Reputasi
  freelancer — Kwitansi Kerja" (baris 101) dan Bagian 7 "Coba Bobol
  AmanBayar" (baris 115); panel reputasi membaca `workHistory` dan
  menampilkan milestone selesai, total dibayar, tepat waktu, sengketa
  (baris 286–295).
- Temuan Hermes soal "Total dibayar" di UI: sudah tampil (baris 291),
  jadi rekomendasi Hermes #3 (tampilkan volume menonjol) sebagian sudah
  terpenuhi — sisa pekerjaannya adalah penekanan (mis. rata-rata nilai
  per milestone) bukan penambahan field.

## 5. Tiga rekomendasi Hermes paling berdampak (sebelum submit 11 Des 15:00 WIB)

1. **Deploy ke testnet asli (wajib).** Tanpa alamat kontrak testnet asli
   dan tx hash di explorer, nilai Demo dipotong juri. Blokir tetap:
   tQDAY (captcha Turnstile menunggu Mad) + repo GitHub (appeal menunggu
   Mad). Bukan pekerjaan kode — pekerjaan Mad.
2. **Tambah "Dispute Timeout".** Kalau arbiter tidak memutus dalam
   14 hari setelah deadline, freelancer bisa memicu `claimExpired`
   (atau klien bisa refund). Menutup temuan 3.2 — satu-satunya temuan
   Medium di review ini. Butuh keputusan desain + tes baru; kerjakan
   hanya dengan gas Mad (perubahan kontrak = putaran 5).
3. **Weighted Reputation (UI).** Jangan hanya tampilkan jumlah
   "Completed", tampilkan juga "Total Volume" secara menonjol agar
   reputation pumping dengan nilai debu terlihat jelas. Sebagian sudah
   ada (total dibayar tampil); tambah rata-rata nilai per milestone
   dan/atau peringatan kalau rata-rata di bawah ambang. Murah, tanpa
   ubah kontrak.

## 6. Yang TIDAK dilakukan

- Tidak ada kode entry yang diubah (review saja, sesuai tugas).
- BLOCKER suspensi GitHub di PREFLIGHT.md tidak diubah; tidak ada
  deploy/daftar/submit.
- Skor rubrik dikoreksi di `rubrik-aevum.md` (bagian "KOREKSI HERMES
  PUTARAN 4"); siklus HARNESS2 dicatat di `HARNESS2.md` (Siklus 4).
