# BEDAH JUARA — AmanBayar vs lapangan Aevum, putaran 4

Tanggal: 6 Des 2026, ~23:25 WIB. Perintah Emmi (dari Mad: kelanjutannya
gimana — cek progress terus sampai bisa nyingkirin posisi 2, cara apa pun
yang sah). BEDAH + REKOMENDASI SAJA — tidak ada kode entry yang diubah,
PREFLIGHT.md tidak diubah, tidak ada deploy/daftar/submit.

Aturan yang dipegang: tidak menyontek teks juara (semua ringkasan di bawah
ditulis ulang dengan kata sendiri, bukan salinan), tidak ada akun ganda,
tidak ada mainin juri, tidak ada pelanggaran aturan platform.

## 0. Yang dicek (sumber + tanggal)

- Halaman resmi DoraHacks (dorahacks.io/hackathon/qday/detail) — dibaca
  ulang 6 Des 2026; crawl yang tersedia bertanggal 13 Nov 2026 (stale),
  isinya sama dengan yang sudah ada di dossier (timeline, hadiah, rubrik).
  Tidak ada perubahan aturan.
- qday.io/builder-challenge — dibaca ulang 6 Des 2026 (crawl 1 hari lalu):
  hitung mundur ~4 hari 23 jam saat crawl, hadiah dan rubrik sama.
- hackathonradar — crawl 1 hari lalu: **759 peserta, 68 proyek estimasi**
  (dossier 4 Des: 697 peserta / ~62 proyek — lapangan tumbuh).
- Artikel dev.to Aevum Clearing House (2 Des 2026) — sensus repo publik
  challenge: **169 repo** (Invoices 74, Escrow 44, Spend caps/session keys
  ~40, x402 6, Netting 0 sebelum ACH).
- Artikel dev.to Brake (22 Nov 2026) + aiwithghost mirror — tidak berubah
  dari dossier.
- Repo RelayPay (github.com/honyg143/Relaypay) — dibaca ulang 6 Des 2026:
  tidak berubah dari dossier (deploy 20 Nov, target submit 9 Des).
- Artikel Parapet (aiwithghost, 2 Des 2026) — BARU sejak dossier.
- Docs Aevum Pay (aevum-pay.vercel.app/docs) — BARU sejak dossier,
  dibaca penuh 6 Des 2026 (V1–V4).
- Artikel SurePay di dev.to daringmarten (30 Nov 2026) — BARU, bukti tipis.
- Pencarian GitHub "Aevum escrow tUSD8" 6 Des 2026: AevumGuard
  (AIsuyue/aevum-guard, dibuat 4 Des 2026), AevumAgentEscrow (Facebook,
  18 Nov 2026), AevumPay AI (Ifiok Udoma, live testnet), AgentFi
  (job escrow ERC-8183 — hanya di kode, belum deploy).
- Daftar buidl DoraHacks (dorahacks.io/hackathon/qday/buidl) TIDAK bisa
  dibuka (HTTP 405, 6 Des 2026) — tidak dicoba ulang dengan cara lain.
- Lokal: README.md, rubrik-aevum.md, REVIEW-JALUR-LAIN.md, DEMO-REPORT.md,
  src/AmanBayar.sol (333 baris), ASET_GUDANG.md, repos-baru/.

## 1. KOREKSI BESAR: klaim "escrow belum diambil siapa pun" SUDAH SALAH

Dossier 4 Des 2026 menulis: "escrow milestone belum diambil peserta
terlihat mana pun". Per 6 Des 2026 klaim itu **salah**:

- Sensus penulis ACH: **44 repo escrow** dari 169 repo publik challenge.
  Angka 44 itu klaim satu penulis (belum diverifikasi independen — butuh
  akses GitHub search untuk membuktikan), TAPI arahnya terkoroborasi oleh
  nama-nama yang bisa dicek satu per satu: AevumGuard (vault + escrow,
  dibuat 4 Des, sudah deploy + demo live), RelayPay RelayDrops (escrow
  daftar klaim), AevumAgentEscrow (deploy 18 Nov, end-to-end tUSD8 asli),
  AevumPay AI (escrow proof-of-delivery, live testnet, 0,8 + 0,2 tUSD8),
  AgentFi (job escrow di kode).
- Artinya: AmanBayar adalah **satu dari ~44 escrow**, bukan satu-satunya.
  Posisi "escrow" sebagai pembeda sudah habis. Self-review putaran 1–3
  yang masih memakai premis itu harus dikoreksi — termasuk baris
  "Inovasi 8,5/10" di rubrik putaran 3 yang bersandar pada "escrow belum
  diambil siapa pun".
- Yang MASIH benar: tidak ada escrow terlihat yang punya kombinasi
  (a) freelancerAccept anti-rug-pull, (b) arbitrase + fee arbiter,
  (c) klaim otomatis pasca-deadline dengan aturan sengketa pasca-deadline.
  Itu pembeda *fitur*, bukan pembeda *kategori* — dan fitur bisa ditiru
  dalam sehari oleh 44 pesaing. Putaran 4 harus mencari lompatan kategori,
  bukan tambah fitur (lihat §5).

## 2. Lima terkuat saat ini (berdasarkan bukti, BUKAN ranking resmi)

Belum ada pemenang (judging 12–14 Des). Urutan di bawah adalah urutan
kekuatan bukti per 6 Des 2026, versi bedah ini:

### 2.1 Aevum Pay — terkuat secara keseluruhan
- Apa: invoice untuk manusia + agen AI, satu keluarga kontrak V1→V4.
  V3 live sejak 4 Des (batch 128 invoice/tx, netting 128, delegasi
  sub-agen hierarkis, guardian kill-switch). V4 sudah jalan epoch run.
- Bukti angka (dokumen mereka, dibaca penuh): **21.383 pembayaran
  di-netting live di 289 settlement (V2+V3+V4)**; satu run 129 settlement
  me-netting 903 pembayaran, gross 6,29 → 1,531 bergerak (75,7% tidak
  pernah bergerak); payBatch 36% lebih murah dari bayar satuan; gas
  128-set ~9,5M. SDK TypeScript, x402 per-request, anchor attestation
  post-quantum ML-DSA-65, merchant names (confirmation of payee).
- Desain yang patut dicatat (bukan ditiru mentah): kontrak TIDAK PERNAH
  memegang dana (saldo 0 sebelum/sesudah tiap call, invariant-tested);
  agen tidak bisa mengarang pembayaran (payAsAgent hanya terima invoiceId,
  tanpa parameter penerima/jumlah); netting dihitung gross untuk agen
  supaya limit tidak bisa dicuci lewat siklus.
- Kelemahan mereka (jujur): **tidak ada escrow sama sekali** (sengaja,
  non-custodial); tidak ada arbitrase/sengketa; tidak ada alur freelancer
  (pekerja lepas tidak dibayar lewat sini); tidak ada adversarial corpus.
- Ancaman buat kita: mereka sudah menguasai "invoice + payee + agen +
  netting" — kalau kita hanya menambah fitur invoice/payee, kita kalah
  telak di kedalaman. Jangan kejar mereka di arena itu.

### 2.2 Aevum Clearing House (ACH) — paling orisinal
- Apa: clearing house untuk agen AI — voucher x402 kumulatif, settlement
  multilateral per epoch, hanya net yang bergerak.
- Bukti angka: **6.120 pembayaran, 7 transaksi on-chain, 16,85 → 0,80
  bergerak (95% tidak bergerak)** di fork; live: **389.789 pembayaran
  di 611 settlement, 96,8% tidak bergerak**; gas per epoch ~750k vs ~77M
  per-call (~100x lebih hemat). 44 tes Foundry + invariant campaign +
  Slither (temuan di-SECURITY.md) + CI + gas snapshot + JUDGING.md yang
  memetakan 7 kriteria ke repo + server MCP + paket npm.
- Pelajaran pola (bukan topik): riset lapangan DULU (sensus 169 repo
  menemukan netting = 0, lalu bangun lapisan yang bisa dipakai semua
  orang), dan "juri tidak membaca README, mereka menonton" — dashboard
  live clearing floor + tombol Inject yang mempertontonkan serangan
  ditolak 3 lapis.
- Kelemahan mereka (jujur): hanya agen-ke-agen, tidak ada use case
  manusia/freelancer; otorisasi node adalah janji, bukan jaminan;
  netting butuh siklus (tidak hemat kalau semua bayar satu merchant).
- Ancaman buat kita: mereka memegang Inovasi 20 hampir sendirian
  (netting = satu-satunya di 169 repo). Kita tidak bisa mengalahkan
  mereka di orisinalitas mekanisme — harus menang di arena lain.

### 2.3 Brake — primitif paling tajam
- Tidak berubah dari dossier: EIP-3009 cancelAuthorization, agen hanya
  bisa membatalkan (bukan membayar), 131 tes, live app, demo 3 menit,
  hero run 71,1 detik, angka p50/p95, pengakuan jujur atas keterbatasan
  ("hanya mencegah yang terdeteksi", stop budget hanya mengikat jalur
  Brake). Kekuatan: satu primitif, bukti penuh, narasi tajam.
- Kelemahan (jujur): sempit (hanya cancel), bukan alur pembayaran
  lengkap; tidak ada escrow, tidak ada arbitrase.

### 2.4 Parapet — bukti keamanan paling agresif (BARU)
- Apa: Confirmation of Payee untuk agen — kontrak memeriksa nama
  terdaftar lawan alamat sebelum uang bergerak, lalu cap per pembayaran,
  budget harian, band persetujuan, kunci agen kedaluwarsa, kunci kode
  sekali pakai untuk penarikan/ubah aturan.
- Bukti angka: **187 percobaan hostile di 15 kategori** (prompt
  injection, overspending, nama mirip, replay, kunci kedaluwarsa,
  serangan code lock, dst) lawan kontrak yang sudah deploy; skrip
  re-run membaca **245 transaksi hasil dari chain tanpa kunci** dan
  memeriksa hasilnya lawan ekspektasi. Live demo + repo MIT.
- Pelajaran pola: **bukti keamanan = korpus serangan yang bisa
  di-re-run siapa pun dari chain**, bukan klaim "kami aman". Ini pola
  yang langsung menyerang kriteria Safety 15 + Technical 15 — dan
  AmanBayar belum punya padanannya (tes 39/39 adalah tes unit, bukan
  korpus hostile yang bisa di-re-run dari chain).
- Kelemahan mereka (jujur): tidak ada escrow, tidak ada milestone,
  tidak ada sengketa; hanya memeriksa SIAPA dibayar dan BERAPA —
  bukan APA yang dikerjakan.

### 2.5 RelayPay — paling lengkap sebagai produk
- Tidak berubah dari dossier: 6 halaman (Dashboard, Bulk Pay, CSV
  Upload, AI draft, Scheduled, RelayDrops), deploy 20 Nov, target
  submit 9 Des. RelayDrops adalah escrow daftar klaim (dana tak
  diklaim kembali ke pemberi setelah deadline).
- Kelemahan (jujur): tidak ada arbitrase/sengketa, tidak ada
  freelancerAccept, tidak ada korpus hostile, tidak ada angka
  adversarial.

### Yang baru tapi belum top-5
- **AevumGuard** (dibuat 4 Des): vault + escrow + approval queue +
  allowlist merchant + session key, sudah deploy
  (0x5ab27d…), demo live, tabel threat. Ancamannya nyata tapi belum
  ada angka tes/korpus yang terlihat — pantau, bisa naik cepat.
- **SurePay** (30 Nov): invoice terverifikasi payee, kedua kontrak
  deploy — tapi bukti publik hanya satu paragraf diary. Belum bisa
  dinilai; jangan dilebih-lebihkan, jangan diabaikan.
- **AgentFi**: job escrow ERC-8183 hanya di kode, belum deploy;
  satu invoice 1 tUSD8 dibayar live di testnet (blok 4.030.463).

## 3. Bedah kata per kata per rubrik resmi

Teks rubrik di bawah diringkas dari halaman resmi DoraHacks (dibaca
6 Des 2026). Perbandingan memakai bukti yang bisa dicek, bukan kesan.

### UX & presentation (15) — AmanBayar saat ini ~12/15 (self R3 13,5)
- Yang diminta: antarmuka intuitif + onboarding cepat, status jelas,
  error bahasa biasa; narasi pitch yang ringkas dan percaya diri.
- Mereka: Aevum Pay "coba dalam 2 menit" (faucet → connect → buat
  invoice → bayar → receipt + QR + CSV export); ACH "buka halaman,
  settlement pertama mendarat dalam 1 menit" + live floor yang bergerak;
  Brake live app + demo 3 menit; RelayPay 6 halaman + CSV upload.
- Kita: web satu halaman, aksi dinamis per milestone, status pending
  anti double-click, smoke 23/23, mobile tanpa overflow. YANG BELUM:
  tidak ada live deployment yang bisa dibuka juri (fork lokal saja),
  tidak ada video, tidak ada uji MetaMask nyata. **Ini celah terbesar
  kedua setelah deploy.**
- Mereka punya, kita belum: URL live yang bisa diklik juri tanpa setup.
- Kita punya, mereka belum: alur Terima/batal bersama yang terlihat di
  UI (freelancerAccept) — tapi belum bisa ditonton karena belum live.

### Demo (10) — AmanBayar saat ini ~7/10 (self R3 8)
- Yang diminta: eksekusi end-to-end yang bisa direproduksi di testnet,
  tx hash + link explorer + perubahan state yang bisa diverifikasi.
- Mereka: Aevum Pay 21.383 pembayaran live; ACH 389.789 pembayaran
  live; Brake hero run 71,1 dtk + semua tx hash; RelayPay deploy 20 Nov
  + tx deploy; Parapet 245 tx hasil serangan yang bisa dibaca ulang.
- Kita: fork lokal dengan tUSD8 asli + tx hash tercatat (deploy
  0xf23B…; createEscrow 0xb07d…; release 0x454e…; claim 0xeb83…).
  Fork BUKAN testnet — juri tidak bisa memverifikasi ulang tanpa
  menjalankan fork sendiri. **Demo kita saat ini adalah bukti
  kelas-dua di mata rubrik ini.** Naik hanya lewat deploy testnet
  asli + video (sudah direncanakan, masih diblokir tQDAY + repo).

### Documentation (10) — AmanBayar saat ini ~9,5/10 (sesuai self R3)
- Yang diminta: README turnkey + flowchart arsitektur + env vars +
  alamat testnet + langkah reproduksi; kedalaman integrasi + contoh
  API + batasan yang diketahui + roadmap.
- Mereka: ACH JUDGING.md + SECURITY.md (Slither triage) + CI; Aevum
  Pay docs 566 baris dengan contoh SDK lengkap + matematika netting +
  model consent; Brake artikel dev.to + repo.
- Kita: README + DEMO-REPORT + dossier + riset builder + disclosure
  AI + keputusan desain sengketa pasca-deadline. YANG KURANG: alamat
  kontrak testnet asli (belum deploy), flowchart arsitektur (README
  punya diagram teks, bukan flowchart), roadmap mainnet (hanya disebut
  sepintas). Ini kriteria terkuat kita — pertahankan, tambah flowchart
  + roadmap di putaran 4 (murah, +0,5 poin).

### Innovation & originality (20) — AmanBayar saat ini ~14/20 (self R3 17 — TERLALU TINGGI)
- Yang diminta: pendekatan segar, non-derivatif, melampaui template
  dan submission yang sudah ada; mekanisme agentic kreatif / primitif
  pembayaran baru / model bisnis on-chain baru.
- Fakta lapangan: escrow = 44/169 repo; invoice = 74/169. "Escrow
  milestone" saja TIDAK LAGI segar — itu template kedua terbanyak.
  ACH memegang netting (0→1). Aevum Pay memegang netting invoice +
  consent EIP-712 + PQ anchor. Brake memegang cancel-as-primitive.
  Parapet memegang korpus hostile.
- Yang tersisa buat kita: freelancerAccept (jaminan on-chain "lihat
  dulu, kerja kemudian") + aturan sengketa pasca-deadline — keduanya
  nyata tapi kecil dan mudah ditiru. **Self 17/20 tidak bertahan
  melawan lapangan ini; nilai jujur hari ini ~14/20.** Satu-satunya
  jalan naik adalah lompatan kategori di §5, bukan tambah fitur.
- Peringatan: rubrik menghukum "derivative". Menyalin pola netting
  ACH/Aevum Pay atau korpus Parapet mentah-mentah = derivatif.
  Lompatan harus di arena yang belum diambil siapa pun (lihat §5).

### Technical quality & platform integration (15) — ~13/15 (self R3 14,25 — sedikit tinggi)
- Yang diminta: adopsi idiomatik tooling platform (smart account,
  session key, spending limit, identitas) + ketahanan + kode bersih
  + tes + keamanan smart contract.
- Mereka: ACH 44 tes + invariant + Slither + CI + session key +
  ERC-8004; Aevum Pay V1–V4 + SDK + ERC-1271 + EIP-3009 + allowlist;
  Brake 131 tes; Parapet 187 serangan.
- Kita: 39/39 tes (37 unit + 2 fork tUSD8 asli), safe-transfer,
  Shanghai-safe, tanpa library, reentrancy guard, fee-on-transfer
  ditolak. YANG BELUM: tidak ada session key / smart account /
  spending limit (bukan kebutuhan escrow, tapi rubrik menyebutnya
  eksplisit — juri bisa memotong); tidak ada invariant campaign;
  tidak ada Slither/static analysis yang dicatat; tidak ada CI.
- Kita punya, mereka belum: kombinasi accept + arbitrase + klaim
  otomatis dalam satu kontrak kecil yang bisa diaudit dalam satu file.

### Real-world utility (15) — ~11/15 (self R3 12 — sedikit tinggi)
- Yang diminta: solusi praktis untuk audiens jelas dengan demand
  nyata, pas ke workflow merchant/agen; model bisnis + distribusi +
  roadmap ke mainnet.
- Mereka: RelayPay (payroll batch + CSV = workflow finance nyata);
  Aevum Pay (invoice + netting = workflow merchant nyata);
  Brake (agen bayar tagihan = workflow finance nyata).
- Kita: freelancer tidak dibayar = masalah nyata dan besar. TAPI:
  tidak ada pengguna nyata, tidak ada model bisnis (fee arbiter
  opsional 0–10% ada tapi bukan model bisnis entry), tidak ada
  roadmap mainnet yang ditulis. **Semua pesaing top juga lemah di
  sini (tidak ada yang punya pengguna nyata)** — jadi ini bukan
  tempat kita kalah telak, tapi tempat lompatan §5 bisa menang:
  lompatan itu justru memberi jawaban "kenapa ini dipakai besok".

### Safety, trust & controls (15) — ~12/15 (self R3 14,25 — TERLALU TINGGI)
- Yang diminta: least-privilege, expiry sesi, spend cap, proteksi
  kunci bocor / runaway spending / prompt injection; review transaksi
  + approval, revocation instan, privasi, audit trail on-chain.
- Mereka: Parapet (cap + budget harian + band approval + kunci
  kedaluwarsa + code lock + 187 serangan); Aevum Pay (spend limit +
  expiry + revoke instan + allowlist + consent bertanda tangan);
  ACH (session key + strike 3x freeze + ERC-8004); Brake (maxStops
  + expiry grant + agent tidak pegang signature).
- Kita: arbiter pihak ketiga wajib, escrow dibatalkan terkunci,
  cap 20 milestone, deadline masa depan, freelancerAccept,
  safe-transfer, fee-on-transfer ditolak. YANG BELUM: tidak ada
  spend cap / session expiry (bukan fitur escrow), tidak ada
  korpus hostile yang bisa di-re-run, tidak ada revocation instan
  untuk freelancer (accept tidak bisa dicabut — ini sengaja, tapi
  juri bisa bertanya). **Self 14,25/20 tidak bertahan; nilai jujur
  ~12/15.** Parapet menunjukkan standar bukti baru di kriteria ini:
  klaim keamanan tanpa korpus serangan = klaim kosong.

### Ecosystem contribution (tanpa bobot, kriteria ke-8)
- Yang diminta: kode modular open-source yang bisa dipakai ulang
  (SDK, library komponen, template) + nilai komunitas.
- Mereka: ACH (SDK npm + MCP server + template yang bisa dipakai
  proyek lain); Aevum Pay (SDK TypeScript + contoh x402); starter
  kit resmi.
- Kita: satu file kontrak + web statis. Belum ada SDK/library yang
  bisa dipakai ulang. **Ini celah yang murah ditutup oleh lompatan
  §5** (kwitansi kerja = primitif yang bisa dipakai proyek lain).

## 4. Ringkasan skor lapangan (jujur, bukan self-review)

| Kriteria | Bobot | Self R3 | Bedah ini (vs lapangan) | Alasan utama selisih |
|---|---|---|---|---|
| UX | 15 | 13,5 | ~12 | Belum ada URL live |
| Demo | 10 | 8 | ~7 | Fork, bukan testnet |
| Dokumentasi | 10 | 9,5 | ~9,5 | Tetap |
| Inovasi | 20 | 17 | ~14 | Escrow = 44/169 repo |
| Technical | 15 | 14,25 | ~13 | Tanpa invariant/Slither/CI |
| Real-world | 15 | 12 | ~11 | Tanpa pengguna/roadmap |
| Safety | 15 | 14,25 | ~12 | Tanpa korpus hostile |
| **TOTAL** | **100** | **~88,5** | **~78,5** | Self-score inflated vs lapangan baru |

Catatan: ~78,5 ini BUKAN skor juri — ini perkiraan bedah terhadap
lapangan yang terlihat 6 Des 2026. Hermes menilai ~79–80 saat rug-pull
masih ada; setelah putaran 3 menutupnya, angka Hermes yang setara
kira-kira ~82–84. Bedah ini lebih rendah karena lapangan BERUBAH
(Aevum Pay V3/V4, ACH, Parapet muncul setelah self-review putaran 3).
Dengan deploy testnet + video saja (tanpa lompatan), perkiraan naik ke
~84–86 — cukup untuk top 5, belum cukup untuk posisi 2 (Aevum Pay dan
ACH sudah di ~90+ secara bukti). Dengan lompatan §5 + deploy + video,
perkiraan ~90–92 — bersaing posisi 2.

## 5. SATU LOMPATAN: "Kwitansi Kerja" — escrow yang membangun reputasi portabel

### Masalah yang belum dijawab siapa pun di lapangan
Semua 44 escrow menjawab "dana aman". Tidak satu pun menjawab pertanyaan
berikutnya yang ditanyakan setiap freelancer di dunia nyata: **"Setelah
saya dibayar lewat escrow ini, apa buktinya buat klien berikutnya?"**
Freelancer tanpa riwayat harus meyakinkan klien baru dari nol, setiap
kali — dan klien baru tidak punya cara murah untuk tahu apakah freelancer
ini pernah menyelesaikan pekerjaan dan dibayar dengan bersih.

Bukti dari lapangan: AgentFi menulis reputasi dari pembayaran yang sudah
selesai (ERC-8004) di kode — **belum deploy**. ACH memakai registrasi
ERC-8004 untuk agen, bukan kwitansi kerja untuk manusia. Aevum Pay punya
receipt per invoice, tapi tidak mengakumulasi reputasi apa pun.
**Tidak ada satu pun entri yang sudah deploy yang mengubah escrow menjadi
reputasi.** Itu celah kategori, bukan celah fitur.

### Lompatan (satu kalimat)
Setiap milestone yang selesai menulis **Kwitansi Kerja on-chain** —
catatan permanen dan bisa diverifikasi siapa pun (freelancer, jumlah,
tepat waktu atau tidak, ada sengketa atau tidak) — sehingga escrow
bukan lagi sekadar brankas, melainkan **mesin yang membangun reputasi
portabel freelancer**, dan klien berikutnya bisa memeriksa reputasi itu
dalam satu panggilan sebelum mengunci dana.

### Desain konkret (bisa dibangun sebelum 11 Des, tanpa ubah arsitektur)
1. **Event + view di kontrak** (tambahan kecil, tanpa ubah alur dana):
   `WorkReceipt(escrowId, freelancer, client, amount, onTime, disputed)`
   di-emit setiap `releaseMilestone` dan `claimExpired` berhasil;
   `function workHistory(address freelancer) view returns (uint256
   completed, uint256 totalPaid, uint256 onTimeCount, uint256
   disputeCount)` membaca event (atau counter storage murah).
   Tidak ada trust assumption baru: kwitansi hanya bisa ditulis oleh
   kontrak itu sendiri, dan hanya saat dana benar-benar pindah.
2. **Panel "Reputasi freelancer" di web**: sebelum klien membuat
   escrow baru, panel menampilkan riwayat freelancer dari chain
   (selesai X, total dibayar Y tUSD8, tepat waktu Z%, sengketa N).
   Klien baru memeriksa dalam 30 detik — inilah momen "lihat dulu"
   yang kedua: pertama lihat dana, lalu lihat orangnya.
3. **Bukti yang bisa di-re-run**: skrip `script/Receipts.s.sol` atau
   halaman "Coba cek" yang membaca receipt dari chain dan mencetak
   ringkasannya; juri bisa memverifikasi satu kwitansi dari explorer
   tanpa percaya README.
4. **Bukan derivatif**: ini bukan netting (ACH/Aevum Pay), bukan
   cancel (Brake), bukan payee-check (Parapet/SurePay), bukan batch
   (RelayPay). Ini primitif baru di lapangan ini: **escrow →
   reputasi**. Dan ini menjawab kriteria 8 (Ecosystem): kwitansi
   kerja adalah komponen yang bisa dipakai proyek lain (mis. pasar
   kerja, agen perekrut) tanpa memakai seluruh AmanBayar.

### Dampak per rubrik (perkiraan jujur)
- Inovasi 20: 14 → **17–18** (+3–4). Satu-satunya primitif baru
  yang belum ada di 169 repo; mengubah kategori entry.
- Real-world 15: 11 → **13–14** (+2–3). Menjawab "kenapa dipakai
  besok": freelancer kembali karena reputasinya menumpuk; klien
  kembali karena bisa memeriksa.
- Ecosystem (tanpa bobot, tapi penentu top 5): 0 → **kuat**.
  Kwitansi adalah SDK-able primitive; proyek lain bisa membaca
  `workHistory` tanpa fork.
- Safety 15: tidak naik langsung (kwitansi bukan kontrol keamanan),
  tapi mendukung: sengketa yang tercatat membuat perilaku buruk
  terlihat permanen — disinsentif yang tidak dimiliki escrow lain.
- UX 15: +0,5–1 kalau panel reputasi tampil sebelum createEscrow
  (klien memeriksa dulu, baru mengunci).
- Technical 15: +0,5 kalau event + view dites (tes baru 3–5).
- Total lompatan saja: **+6–8 poin** (78,5 → ~85–86), sebelum
  deploy + video. Dengan deploy + video: **~90–92**.

### Yang BUKAN lompatan (jangan kerjakan sebagai pengganti)
- Tambah fitur invoice/payee-check: Aevum Pay + Parapet sudah jauh
  di depan; derivatif, rubrik menghukum.
- Netting escrow: ACH/Aevum Pay sudah memegangnya; derivatif.
- "Lebih banyak tes" saja: perlu (lihat §6), tapi bukan lompatan —
  itu pertahanan, bukan serangan.
- Ganti nama / rebrand / polish visual saja: variasi, bukan lompatan.

## 6. Pendukung wajib (bukan lompatan, tapi tanpa ini lompatan tidak terlihat)

1. **Korpus hostile "Coba Bobol AmanBayar" (pola Parapet, diterapkan
   ke escrow — bukan salinan).** Skrip re-run yang mengeksekusi 7+
   serangan yang sudah dikenal lawan kontrak dan memeriksa tiap
   serangan GAGAL dari chain: (a) cancel sepihak setelah accept,
   (b) front-run claimExpired dengan dispute pasca-deadline,
   (c) arbiter = klien/freelancer, (d) release ganda milestone yang
   sama, (e) claim sebelum deadline, (f) token tanpa return bool,
   (g) token fee-on-transfer. Sebagian besar sudah ada sebagai tes
   unit (39/39) — kerjaannya adalah membungkusnya jadi korpus yang
   bisa di-re-run siapa pun dari chain + satu halaman demo yang
   mempertontonkan tiap serangan ditolak. Dampak: Safety 12 → ~13,5,
   Technical 13 → ~14. Biaya: sedang (1 hari).
2. **Deploy testnet asli + video 3 menit** — tetap pengungkit
   terbesar di luar lompatan (Demo 7 → 9,5, UX 12 → 13,5). Masih
   diblokir: tQDAY (captcha Turnstile menunggu Mad) + repo GitHub
   (appeal menunggu Mad). Tanpa ini, lompatan pun tidak bisa
   ditonton juri.
3. **Flowchart arsitektur + roadmap mainnet di README** — murah
   (+0,5 Dokumentasi), dan roadmap menjawab Real-world "path to
   scale" yang diminta rubrik.
4. **Slither + invariant test + CI badge** — murah (pola ACH),
   menutup selisih Technical. Jangan klaim "audit" — tulis jujur
   "static analysis + invariant, bukan audit".

## 7. Aset gudang yang BELUM dipakai dan relevan

- **hyperframes** (ransel): merakit video demo dari frame/screenshot
  Playwright — relevan untuk blocker video 3 menit. Belum dipakai
  AmanBayar sama sekali.
- **stagehand / agent-browser** (repos-baru, import OK): menjalankan
  demo web di browser nyata secara terskrip untuk rekaman video —
  alternatif perekaman manual. Belum dipakai.
- **Playwright** (sudah dipakai, smoke 23/23): bisa diperluas dari
  smoke test menjadi **rekaman demo terskrip** (klik Terima → Rilis →
  Klaim → panel Kwitansi) untuk video.
- **mlflow** (sudah dipakai): catat run korpus hostile + run
  kwitansi seperti run tes sebelumnya — bukti angka yang konsisten.
- **mem0 / graphiti** (repos-baru, import OK): pola graf reputasi
  off-chain — TIDAK direkomendasikan untuk putaran 4 (scope creep;
  kwitansi on-chain sudah cukup; graf hanya jadi indeks baca).
- **langgraph** (sudah dipakai di BuktiDelphi): tidak relevan untuk
  lompatan ini.
- Catatan: semua pola di atas hanya dibaca sebagai teks / dipakai
  lewat venv yang sudah ter-install — tidak ada kode ransel yang
  dijalankan tanpa keputusan Mad.

## 8. Yang berubah vs rencana sebelumnya

1. **Dossier harus dikoreksi**: "escrow belum diambil siapa pun"
   → salah; escrow = 44/169 repo. Rekomendasi: perbarui bagian Aevum
   di ATM_DOSSIER.md dengan sensus ini + 5 nama baru (Aevum Pay, ACH,
   Parapet, AevumGuard, SurePay) sebelum putaran 4 dimulai.
2. **Self-score R3 ~88,5 direvisi turun ke ~78,5** (bedah lapangan)
   — bukan karena kode memburuk, tapi karena lapangan membaik
   (Aevum Pay V3/V4, ACH, Parapet muncul setelah R3). Ini koreksi
   kalibrasi, bukan kegagalan build.
3. **Prioritas putaran 4 berubah**: sebelumnya "deploy + video saja".
   Sekarang: **(1) Kwitansi Kerja, (2) korpus hostile, (3) deploy +
   video, (4) flowchart + roadmap + Slither/CI**. Urutan ini karena
   deploy + video masih diblokir Mad (tQDAY + repo), sementara (1)
   dan (2) bisa dikerjakan SEKARANG tanpa blokir itu — dan keduanya
   menaikkan skor yang bisa dinilai dari kode + fork.
4. **Target realistis**: tanpa lompatan + tanpa deploy = tengah
   lapangan (~62–68 proyek). Dengan deploy + video saja = top 5.
   Dengan lompatan + deploy + video = bersaing posisi 2
   (~90–92/100). Posisi 1 butuh Aevum Pay/ACH tergelincir — di luar
   kendali kita; jangan dijanjikan.

## 9. Langkah berikutnya (untuk parent / Emmi)

1. Sampaikan ke Mad: **dua hal yang hanya Mad bisa lakukan tetap
   menahan segalanya** — (a) captcha Turnstile faucet tQDAY di
   browser langsung (tab masih terbuka, alamat terisi), (b) kirim
   formulir appeal GitHub (sudah dibuka, kosong, menunggu Mad).
   Tanpa (a)+(b), entry tidak bisa deploy dan tidak bisa submit —
   lompatan apa pun tidak menyelamatkan deadline 11 Des 15:00 WIB.
2. Minta gas putaran 4 (Kwitansi Kerja + korpus hostile) — kerjakan
   sekarang selagi menunggu (a)+(b), karena tidak butuh testnet
   asli maupun repo.
3. Perbarui dossier Aevum (koreksi §1) sebelum putaran 4 dimulai.
4. Setelah (a) berhasil: deploy → verifikasi explorer → rekam video
   3 menit dari NASKAH_VIDEO.md (tambah segmen Kwitansi 30 detik) →
   daftar + submit DoraHacks → verifikasi status di halaman resmi.

## 11. Catatan alat (update 6 Des ~18:31 WIB, dari MEMORY tim)

Saat bedah ini ditulis, Perplexity dan Arena.ai sudah MASUK (Perplexity
sebagai "Tusk Digital", paket gratis; Arena.ai sebagai
tuskdigital235@gmail.com, Agent Mode bisa dibuka — terverifikasi di
browser cloud 6 Des 18:28–18:31 WIB). Gemini juga sudah masuk sebagai
"Tusk Digital". Consensus DILEWATI per perintah Mad (halaman Sign Up
error). OpenCode HIDUP pakai kunci Gemini via surrogate (tes sesi utama
19:19 WIB berhasil, jawab dalam ~5 detik; stdin harus ditutup dengan
</dev/null). Artinya putaran 4 bisa memakai Perplexity untuk cek fakta
bersitasi, Arena.ai untuk pembanding, dan OpenCode sebagai tangan kode
— tiga jalur yang saat audit pagi masih tertahan. Tetap berlaku: Gemini
CLI tidak otomatis aktif dari login browser; butuh langkah terpisah.

## 10. Sumber (untuk verifikasi ulang)

- DoraHacks: https://dorahacks.io/hackathon/qday/detail
- QDay: https://qday.io/builder-challenge
- Starter kit docs: https://aevum-starter-kit.vercel.app/docs
- HackathonRadar: https://www.hackathonradar.com/database/hackathon/aevum-builder-challenge-1-2026 (759 peserta, 68 proyek)
- ACH: https://dev.to/codeswithroh/my-ai-agents-paid-each-other-6120-times-only-7-transactions-hit-the-chain-5cl6 (sensus 169 repo, 6.120 pembayaran / 7 tx, 389.789 live)
- Brake: https://dev.to/edycutjong/give-your-ai-agent-the-cancel-not-the-key-3g4
- RelayPay: https://github.com/honyg143/Relaypay
- Parapet: https://aiwithghost.com/news/news-i-built-confirmation-of-payee-for-ai-agents-that-pay-invoices-and-tried-to-break/ (187 serangan, 15 kategori, 245 tx)
- Aevum Pay docs: https://aevum-pay.vercel.app/docs (21.383 pembayaran di-netting, V3 live 4 Des)
- SurePay: https://dev.to/daringmarten/my-ai-agent-spent-a-week-trying-to-earn-real-money-it-made-013-e36
- AevumGuard: https://github.com/AIsuyue/aevum-guard (dibuat 4 Des 2026)
- AevumPay AI: https://github.com/IfiokUdoma/AevumPay-AI
- AgentFi: https://www.agentfi.cc/how-it-works
- Lokal: ATM_DOSSIER.md (bagian Aevum), rubrik-aevum.md,
  REVIEW-JALUR-LAIN.md, DEMO-REPORT.md, README.md, ASET_GUDANG.md.
