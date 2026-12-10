# AmanBayar — milestone escrow tUSD8 di Aevum

**Lihat dulu, kerja kemudian.** Klien mengunci dana per milestone di kontrak.
Freelancer melihat saldo escrow live dari chain SEBELUM mulai kerja. Kalau
klien hilang, milestone cair otomatis setelah deadline. Kalau sengketa, arbiter
yang dipilih kedua pihak memutuskan — arbiter tidak pernah bisa mengambil dana.

Entry untuk **Aevum Builder Challenge #1** (DoraHacks / QDay).
Build window: 16 Nov–11 Des 2026. Submit tutup 11 Des 2026 15:00 WIB.
Hadiah $1.500 USDT (1: $800, 2: $500, 3: $200).

## AI disclosure (jujur)

Kode entry ini ditulis dengan bantuan **AI coding assistant** (Muse, agen AI).
Aturan resmi challenge tidak menulis apa pun soal AI coding assistant — tidak
dilarang, tidak diizinkan eksplisit di halaman DoraHacks maupun qday.io
(dicek kata per kata, 3 Des 2026; lihat `../VERIFIKASI.md`). Atas keputusan
pemilik entry (Mad, 4 Des 2026 01:23 WIB), entry digas dengan disclosure ini.

Yang dilakukan AI: menulis draf kontrak, tes, dan demo ini. Yang dilakukan
manusia/agen pemeriksa: **semua klaim di README ini diverifikasi sendiri** —
kontrak dikompilasi dengan Foundry, 80 tes dijalankan (68 unit + 9 hostile +
2 fork + 1 invariant), dan alur penuh dieksekusi langsung terhadap tUSD8 asli
di fork lokal Aevum dengan tx hash yang tercatat di `DEMO-REPORT.md`.
Tidak ada angka di bawah yang hanya diambil dari output AI tanpa dieksekusi ulang.

## Cara kerja

Satu kontrak, `src/AmanBayar.sol` (tanpa library eksternal — hanya interface
ERC-20 minimal, supaya bisa diaudit dalam satu file):

1. **Buat escrow** — klien approve tUSD8 lalu `createEscrow(freelancer,
   arbitrator, token, amounts, deadlines, arbitratorFeeBps)`. Total langsung
   terkunci di kontrak. Milestone minimum 1 tUSD8 (putaran 6) — kontrak
   menolak milestone yang lebih kecil supaya escrow tidak bisa di-spam
   milestone debu. Event `EscrowCreated` = kwitansi. Fee arbiter opsional
   (0–1000 bps, maks 10%): hanya dipotong dari milestone yang disengketakan
   saat arbiter memutus, supaya arbiter pihak ketiga punya insentif
   menyelesaikan sengketa. Token fee-on-transfer DITOLAK di sini: kontrak
   mengukur saldo yang benar-benar masuk, jadi token yang memotong fee saat
   transfer tidak bisa membuat kontrak kekurangan dana di payout terakhir.
2. **Terima (anti-rug-pull)** — freelancer `freelancerAccept(id)` setelah
   melihat dana terkunci di chain. Setelah diterima, klien TIDAK BISA lagi
   membatalkan escrow sepihak — batal butuh persetujuan freelancer
   (`approveCancel`). Sebelum diterima, klien masih boleh batalkan sepihak
   (mis. salah alamat). Inilah yang membuat "lihat dulu, kerja kemudian"
   menjadi jaminan, bukan sekadar tampilan.
3. **Rilis** — klien `releaseMilestone(id, i)` saat menerima pekerjaan.
   Dana pindah ke freelancer. Event `MilestoneReleased`.
4. **Klaim (klien hilang)** — freelancer `claimExpired(id, i)` setelah
   deadline milestone lewat, tanpa tanda tangan klien. Event `MilestoneClaimed`.
5. **Sengketa** — arbiter `acceptArbitration(id)` dulu (putaran 6): tanpa
   penerimaan eksplisit, sengketa tidak bisa dibuka dan arbiter tidak bisa
   dibayar fee — sengketa tidak pernah ditugaskan ke arbiter yang tidak
   merespons. Setelah diterima, klien/freelancer `raiseDispute(id, i)`;
   arbiter `resolveDispute(id, i, payFreelancer)` memilih pihak. Arbiter tidak punya
   jalur untuk menerima dana — kecuali fee opsional yang disepakati di awal.
6. **Batal (parsial)** — klien `cancelEscrow(id)` hanya mengembalikan
   milestone yang masih Locked; milestone yang sudah dirilis tetap dibayar,
   yang disengketakan tetap menunggu arbiter. Escrow baru ditandai dibatalkan
   kalau tidak ada lagi sengketa terbuka.
7. **Kwitansi Kerja (putaran 4, lompatan)** — setiap milestone yang dibayar
   ke freelancer menulis kwitansi on-chain: event `WorkReceipt` + penghitung
   `workHistory(freelancer)` = (milestone selesai, total dibayar, tepat
   waktu, sempat disengketakan). Kwitansi hanya bisa ditulis kontrak itu
   sendiri, dan hanya saat dana benar-benar pindah — reputasi ini tidak bisa
   dikarang. Klien berikutnya memeriksa reputasi freelancer di panel web
   (bagian 6) SEBELUM mengunci dana. "Tepat waktu" = dana cair pada/sebelum
   deadline; klaim pasca-deadline tercatat tidak tepat waktu (keterlambatan
   klien yang hilang, bukan freelancer — sengketa dicatat terpisah). Refund
   ke klien tidak menulis kwitansi (freelancer tidak dibayar). Re-run dari
   chain: `script/Receipts.s.sol` + `script/ReceiptsClaim.s.sol` (dua langkah,
   lihat DEMO-REPORT putaran 4).

## Flowchart arsitektur

```
Klien                    AmanBayar.sol (44005 / fork 440050)            Freelancer
  │  1. approve tUSD8 ──────────────┐                                        │
  │  2. createEscrow ──────────────►│  kunci dana per milestone              │
  │                                 │  (totalLocked, deadline, arbiter)      │
  │                                 │                                        │
  │                      3. freelancerAccept ───────────────────────────────►│
  │                         (freelancer melihat saldo live SEBELUM kerja)    │
  │                      3b. acceptArbitration (arbiter menerima peran)     │
  │                         (sebelum ini sengketa tidak bisa dibuka)         │
  │                                 │                                        │
  │  4a. releaseMilestone ─────────►│──► bayar freelancer + Kwitansi Kerja  │
  │  4b. (klien hilang)             │──► claimExpired setelah deadline       │
  │  4c. (tidak sepakat)            │──► raiseDispute → resolveDispute       │
  │                                 │    (arbiter pilih pihak + fee opsional)│
  │  5. cancelEscrow (parsial) ────►│──► hanya milestone Locked dikembalikan │
  │                                 │                                        │
  │                    workHistory(freelancer) ◄── dibaca klien berikutnya  │
  │                    (selesai / total dibayar / tepat waktu / sengketa)   │
  ▼                                 ▼                                        ▼
web/index.html ──► MetaMask ──► tUSD8 (0x4565…3483) ──► explorer-test.qday.info
```

## Roadmap (jujur: rencana, bukan janji)

- **Sekarang (putaran 8, 10 Des 2026):** Kwitansi Kerja + korpus hostile (10
  serangan) + Slither + invariant + CI + milestone minimum 1 tUSD8 +
  `acceptArbitration` + freelancer/arbiter bukan alamat kontrak + view
  "Profil Freelancer" (bagian 8, daftar kwitansi satu per satu) — selesai,
  dites (forge 85/85, smoke 38/38). Belum deploy testnet
  asli, belum video, belum daftar/submit (blokir: tQDAY + repo GitHub).
- **Setelah tQDAY masuk:** deploy ke testnet 44005 → verifikasi explorer →
  update alamat kontrak di web + README → uji MetaMask nyata → rekam video
  demo 3 menit (NASKAH_VIDEO.md + segmen Kwitansi 30 detik) → daftar +
  submit DoraHacks sebelum 11 Des 2026 15:00 WIB.
- **Setelah submit (kalau lolos top 5):** hadir live Demo Day 15 Des,
  3–5 menit, demo kwitansi + korpus hostile secara live.
- **Mainnet (di luar challenge):** TIDAK dijanjikan di sini. Kalau diteruskan:
  audit profesional dulu (saat ini hanya Slither + invariant, bukan audit),
  lalu deploy ke Aevum mainnet dengan alamat tUSD8 mainnet + faucet diganti
  onboarding nyata. Kwitansi Kerja dirancang sebagai primitif yang bisa
  dipakai proyek lain (pasar kerja, agen perekrut) tanpa memakai seluruh
  AmanBayar — cukup baca `workHistory` / event `WorkReceipt`.

## Coba Bobol AmanBayar — korpus hostile (putaran 4)

Bukti keamanan = korpus serangan yang bisa di-re-run siapa pun, bukan klaim
"kami aman". Sembilan serangan yang sudah dikenal, masing-masing HARUS gagal —
dijalankan sebagai tes Foundry (`test/Hostile.t.sol`, re-run:
`forge test --match-contract HostileTest`), dan diringkas di web bagian 7:

1. Cancel sepihak setelah freelancer menerima — ditolak.
2. Front-run klaim dengan sengketa pasca-deadline — klaim tetap berhasil.
3. Arbiter = klien — pembuatan escrow ditolak.
4. Rilis ganda milestone yang sama — rilis kedua ditolak.
5. Klaim sebelum deadline — ditolak.
6. Token tanpa return bool (gaya USDT lama) — transfer tetap jalan.
7. Token fee-on-transfer — pembuatan escrow ditolak.
8. Arbiter menghilang (putaran 5) — sengketa tanpa putusan tidak membuat dana
   stuck selamanya: setelah deadline + 14 hari, freelancer klaim lewat timeout.
9. Sengketa ke arbiter yang tidak pernah menerima peran (putaran 6) —
   sengketa tidak bisa dibuka, arbiter tidak bisa dibayar fee; jalan keluar:
   klien membatalkan escrow yang belum disentuh (refund penuh).
10. Freelancer/arbiter = alamat kontrak itu sendiri (putaran 7) — pembuatan
    escrow ditolak; payout ke kontrak akan terkunci selamanya (tidak ada
    sweep), dan arbiter-kontrak tidak bisa memutus sengketa.

Keamanan (ringkas): reentrancy guard, checks-effects-interactions, tidak ada
owner / backdoor, deadline wajib di masa depan, maksimal 20 milestone, EVM
Shanghai (tanpa opcode Cancun — sesuai Aevum). Arbiter WAJIB pihak ketiga
(kontrak menolak arbiter = klien atau = freelancer, dan freelancer = klien —
putaran 2, 5 Des 2026); escrow yang dibatalkan tidak bisa lagi
dirilis/diklaim/disengketakan (guard `notCancelled` dengan pesan jelas, bukan
gagal transfer yang membingungkan). Transfer memakai helper safe-transfer
gaya SafeERC20 tanpa library: token yang tidak mengembalikan bool (gaya USDT
lama) tetap jalan, token fee-on-transfer ditolak di funding (putaran 3,
6 Des 2026). Analisis statis: Slither 0.11.6, 13 temuan INFO, 0 HIGH/MEDIUM —
triage lengkap di `SECURITY.md` (BUKAN audit). Tes invariant:
`test/AmanBayarInvariant.t.sol` (4 invariant: tidak pernah kekurangan dana,
kwitansi == payout, jumlah kwitansi == milestone dibayar, dana kekal).
CI: `.github/workflows/ci.yml` (forge test + Slither) — aktif begitu repo
GitHub ada (saat ini repo belum bisa dibuat, lihat Status).

### Keputusan desain: sengketa pasca-deadline (putaran 3)

Aturan yang dipilih: **sengketa yang dibuka SETELAH deadline tidak memblokir
klaim freelancer, sengketa yang dibuka SEBELUM deadline tetap memblokir.**
Alasannya: tanpa aturan ini, klien bisa front-run `claimExpired` dengan
`raiseDispute` di menit terakhir setelah deadline lewat, memaksa freelancer
menunggu arbitrase manual padahal kontrak sudah menjanjikan klaim otomatis.
Sebaliknya, sengketa yang dibuka sebelum deadline adalah sengketa yang sah
(ada perselisihan nyata saat pekerjaan masih berjalan) — itu harus diputus
arbiter, bukan dilompati klaim. Implementasi: tiap milestone mencatat
`disputeRaisedAt`; `claimExpired` menerima milestone Disputed hanya kalau
`disputeRaisedAt > deadline`. Setelah klaim berhasil, milestone berstatus
Released sehingga `resolveDispute` tidak bisa lagi dijalankan atasnya —
arbiter tidak bisa membalikkan klaim yang sah. Dites: 2 tes baru
(`testLateDisputeDoesNotBlockClaim`, `testDisputeBeforeDeadlineStillBlocksClaim`).

### Keputusan desain: ambang kwitansi anti-pumping (putaran 5)

Aturan yang dipilih: **hanya milestone &ge; 10 tUSD8 yang menulis Kwitansi
Kerja; milestone debu (< 10 tUSD8) tetap dibayar normal, tapi tidak menulis
kwitansi** — tidak ada penghitung, tidak ada event `WorkReceipt`. Alasannya:
tanpa ambang, penyerang yang mengendalikan dua alamat bisa memompa
`completed` dengan 20 milestone 1 unit (modal hampir nol, hanya gas) dan
menipu klien berikutnya yang membaca panel reputasi. Ambang 10 tUSD8 membuat
satu kwitansi selalu didukung &ge; 10 tUSD8 yang benar-benar pindah, jadi
memompa 2.000 kwitansi butuh &ge; 20.000 tUSD8 modal — bukan lagi gratis.
Ambang dihitung dari NILAI milestone (`m.amount`), bukan payout: pada
sengketa yang diputus untuk freelancer, payout = nilai − fee arbiter, tapi
bobot ekonominya tetap nilai pekerjaannya. Reputasi kini berbobot nilai:
`workHistory.totalPaid` adalah jumlah nilai kwitansi, dan view baru
`avgReceiptValue` mengembalikan rata-rata nilai per kwitansi (0 kalau belum
ada) — panel web bagian 6 menampilkan rata-rata itu plus peringatan kalau
rata-rata di bawah 2&times; ambang (20 tUSD8). Dites: 5 tes baru
(`testDustReceiptNotRecorded`, `testReceiptAtThresholdRecorded`,
`testMixedDustAndBigReceipt`, `testAvgReceiptValue`,
`testPumpingAttackNeedsRealMoney`) + handler invariant diperbarui (hanya
payout yang dikwitansikan yang dilacak — invariant "kwitansi == payout"
tetap lolos).

### Keputusan desain: dispute timeout — freelancer yang klaim (putaran 5)

Aturan yang dipilih: **kalau arbiter tidak memutus dalam 14 hari sejak
sengketa dibuka DAN deadline milestone sudah lewat, freelancer bisa
`claimDisputeTimeout` dan dibayar penuh tanpa fee arbiter.** Alasan memilih
freelancer (bukan refund ke klien): (1) sengketa itu sendiri mengandaikan
pekerjaan sudah diserahkan lalu diperselisihkan — bukan pekerjaan yang belum
ada; (2) default kontrak untuk pihak yang hilang adalah membayar pekerja
(`claimExpired` untuk klien yang hilang; simetri yang sama untuk arbiter
yang hilang); (3) refund-pada-timeout justru membuka celah griefing
sebaliknya — klien bisa menunjuk arbiter kawan yang sengaja diam, lalu
mendapat refund atas pekerjaan yang sudah diserahkan; membayar freelancer
menghapus insentif itu; (4) arbiter selalu mendapat minimal 14 hari (dua
syarat harus terpenuhi — deadline lewat DAN 14 hari sejak sengketa — jadi
sengketa yang dibuka 30 hari sebelum deadline memberi arbiter 30 hari,
sengketa yang dibuka 1 hari sebelum deadline memberi 14 hari); (5) tidak
ada fee karena arbiter tidak melakukan pekerjaan. Setelah klaim timeout,
milestone berstatus Released sehingga `resolveDispute` tidak bisa lagi
membalikkan putusan. Dites: 5 tes baru + 1 skenario korpus hostile
(`testHostileArbitratorDisappears` — dana tidak stuck selamanya).

### Keputusan desain: fee arbiter dibulatkan ke atas (putaran 5)

Aturan yang dipilih: **fee = `(amount * bps + 9999) / 10000` (pembulatan ke
atas, ceiling division)** — bukan pembagian bulat ke bawah. Alasannya:
fee 0 pada milestone kecil (500 unit @ 10 bps = 0) membuat arbiter tidak
punya insentif memutus sengketa kecil; pembulatan ke atas menjamin fee
&ge; 1 unit terkecil kapan pun feeBps > 0 dan amount > 0, dengan kelebihan
maksimal < 1 unit per putusan. Fee tetap 0 kalau feeBps == 0, dan fee yang
sudah bulat tidak berubah. Catatan jujur: pada milestone debu (mis. 1 unit
@ 10%) fee yang dibulatkan ke atas bisa memakan seluruh milestone — satu
alasan lagi memakai milestone &ge; 10 tUSD8. Dites: 4 tes baru
(`testArbitratorFeeRoundsUpToOneUnit`, `testArbitratorFeeRoundsUpOnRefund`,
`testArbitratorFeeExactUnchanged`, `testArbitratorFeeZeroWhenBpsZero`).
Putaran 6: dua tes pembulatan yang memakai milestone 500 unit dipindah ke
milestone minimum yang bisa dibuat (1_000001 unit @ 10 bps → fee 1001,
bukan 1000) — pembulatan ke atas tetap terbukti di ambang minimum.

### Keputusan desain: milestone minimum 1 tUSD8 (putaran 6)

Aturan yang dipilih: **`createEscrow` menolak milestone < 1 tUSD8
(`MIN_MILESTONE_AMOUNT = 1_000000`) dengan pesan "milestone below
minimum"** — satu milestone debu menolak seluruh escrow, tidak ada escrow
setengah jadi. Alasannya: ambang kwitansi putaran 5 (10 tUSD8) hanya
menahan reputasi — kontrak masih bisa di-spam 20 milestone 1 unit yang
mengotori storage + event dan mengaburkan Kwitansi Kerja. Ambang 1 tUSD8
(bukan 10) supaya escrow kecil yang sah tetap bisa dibuat: milestone
1–9 tUSD8 dibayar normal, hanya kwitansinya yang tidak tercatat (aturan
putaran 5, tidak berubah). Alternatif yang ditolak: ambang 10 tUSD8 di
create — akan melarang escrow kecil yang sah dan tidak ada alasannya
selain menyamakan dua ambang. Dites: 4 tes baru
(`testMilestoneBelowMinimumReverts` — 0,5 tUSD8 ditolak,
`testMilestoneAtMinimumAccepted` — 1 tUSD8 diterima,
`testMilestoneAboveMinimumAccepted` — 10 tUSD8 diterima,
`testMilestoneMinimumMixedBatchReverts` — 1 debu di antara yang besar
menolak seluruh escrow) + tes pumping putaran 5 ditulis ulang: serangan
20 milestone debu kini ditolak di create, bukan lagi dirilis tanpa kwitansi.

### Keputusan desain: arbiter harus menerima peran (putaran 6)

Aturan yang dipilih: **arbiter yang ditunjuk harus `acceptArbitration(id)`
secara eksplisit sebelum sengketa bisa dibuka (`raiseDispute`) dan sebelum
arbiter bisa dibayar fee (`resolveDispute`)** — keduanya memeriksa
`arbitratorAccepted` dengan pesan "arbitrator not accepted". Alasannya:
sebelum putaran 6, arbiter ditunjuk tanpa persetujuannya — sengketa bisa
ditugaskan ke seseorang yang tidak pernah merespons, dan satu-satunya
penyelamat adalah dispute timeout putaran 5 (menunggu deadline + 14 hari).
Penerimaan di awal membuktikan arbiter sadar dan aktif SEBELUM freelancer
mulai kerja, jadi deadlock dicegah di sumbernya, bukan dipulihkan setelah
14 hari. Ini melengkapi timeout (yang tetap ada untuk arbiter yang menerima
lalu menghilang), bukan menggantikannya. Yang TIDAK dikunci: rilis, klaim,
dan batal tetap jalan tanpa penerimaan arbiter — hanya arbitrase yang
terkunci, supaya escrow yang arbiternya tidak merespons bukan jalan buntu:
klien bisa membatalkan escrow yang belum disentuh (refund penuh) lalu
membuat escrow baru dengan arbiter yang responsif. Penerimaan bersifat
satu arah (tidak ada "unaccept"), sama seperti `freelancerAccept`. Dites:
7 tes baru (sengketa sebelum accept ditolak oleh klien maupun freelancer,
alur sengketa normal jalan setelah accept + event `ArbitrationAccepted`,
bukan-arbiter tidak bisa accept, accept ganda ditolak, resolve sebelum
accept ditolak, rilis + klaim tetap jalan sebelum accept, batal + refund
tetap jalan sebelum accept) + 1 skenario korpus hostile
(`testHostileDisputeToUnresponsiveArbitrator` — korpus kini 9 serangan)
+ handler invariant mendapat aksi `acceptArb` supaya fuzzer menjangkau
jalur sengketa.

### Keputusan desain: freelancer/arbiter bukan alamat kontrak (putaran 7)

Aturan yang dipilih: **`createEscrow` menolak `freelancer ==
address(this)` dan `arbitrator == address(this)` dengan pesan "freelancer
is contract" / "arbitrator is contract"** — satu `require` yang sama
menutup keduanya (temuan LOW probe penulis R5 §3.1 + §3.3). Alasannya:
payout ke alamat kontrak terkunci selamanya karena kontrak tidak punya
fungsi sweep/fallback, dan arbiter yang adalah kontrak tidak bisa
memanggil `resolveDispute` — sengketa hanya selesai lewat timeout
deadline + 14 hari. Ini kesalahan isi alamat oleh klien, bukan serangan
pihak luar, dan dampaknya LOW — tapi perbaikannya murah (2 baris, 0
risiko regresi) dan menutup satu-satunya jalur dana terkunci selamanya
yang tersisa. Token = `address(this)` TIDAK perlu dicek: call transfer
ke kontrak tanpa fallback gagal dengan sendirinya, jadi `createEscrow`
revert tanpa require tambahan. Dites: 4 tes unit baru (freelancer =
kontrak ditolak + saldo kontrak 0, arbiter = kontrak ditolak + saldo
kontrak 0, escrow normal tetap jalan penuh, alur sengketa + resolve
tetap jalan + kwitansi tercatat) + 1 skenario korpus hostile
(`testHostilePartyIsContractItself` — korpus kini 10 serangan).

## Jalankan sendiri

```bash
# 1. Prasyarat: Foundry (forge 1.10.1). Lihat https://getfoundry.sh
# 2. Tes (tanpa jaringan) + tes fork (butuh internet, baca state testnet):
forge test
forge test --match-contract ForkDemoTest --fork-url https://rpc-test.qday.info

# 3. Demo lokal di fork Aevum (state testnet asli, tUSD8 asli, chain 440050):
anvil --fork-url https://rpc-test.qday.info --hardfork shanghai --chain-id 440050 --port 8555
forge script script/Demo.s.sol --rpc-url http://127.0.0.1:8555 --broadcast --legacy
# Lalu buka web/index.html (file statis, tanpa build step) dan sambungkan
# MetaMask ke jaringan fork / Aevum testnet.

# 4. Deploy ke Aevum testnet asli (butuh tQDAY dari faucet dulu):
#    Wallet deployer testnet-only SUDAH dibuat 4 Des 2026 (lihat "Status"):
#    keystore terenkripsi di keystore/aevum-deployer (mode 600),
#    alamat 0xA5583BADFCa9C893FC08fcE9c2E11BC3F9a83603.
#    forge script script/Deploy.s.sol --rpc-url https://rpc-test.qday.info \
#      --broadcast --legacy --account aevum-deployer
#    (forge/cast membaca keystore dari folder itu; password di
#    keystore/password.txt, mode 600 — kunci TEST saja, tanpa nilai.)
```

Catatan Aevum: RPC `https://rpc-test.qday.info` (HTTPS saja, tanpa WebSocket),
verifikasi kontrak di explorer belum jalan — sertakan alamat + tx hash +
commit di submission, sesuai docs resmi.

## Status (jujur, 10 Des 2026 — putaran 8)

- Kontrak + tes: **85/85 lolos** (72 unit + 10 hostile + 2 fork tUSD8 asli +
  1 invariant; putaran 7 menutup 2 temuan LOW probe penulis R5 §3.1 + §3.3 —
  freelancer/arbiter != address(this) — 5 tes baru, 0 tes lama dihapus;
  korpus hostile 10 serangan, invariant campaign 4 invariant, dan Slither
  0.11.6 diulang: 17 temuan INFO / 0 HIGH/MEDIUM — lihat `DEMO-REPORT.md` +
  `SECURITY.md`).
- Web demo: ethers 6.13.4 di-vendor lokal (`web/vendor/ethers.min.js`,
  sha256 `fd66c046…`, fallback CDN kalau file lokal gagal) — halaman jalan
  tanpa internet kecuali baca chain; putaran 4: panel "Reputasi freelancer"
  (bagian 6, baca `workHistory` on-chain sebelum klien mengunci dana) +
  bagian 7 "Coba Bobol AmanBayar" (7 serangan + cara re-run); putaran 5:
  bagian 6 menampilkan rata-rata nilai per kwitansi + peringatan reputasi
  tipis, bagian 7 menjadi 8 serangan (arbiter menghilang), tombol baru
  "Klaim timeout sengketa"; putaran 6: tombol baru "Terima arbitrase
  (arbiter)" + status penerimaan arbiter di tampilan escrow + validasi
  milestone minimum 1 tUSD8 di form buat escrow, bagian 7 menjadi
  9 serangan (sengketa ke arbiter tak-merespons); smoke test Playwright
  **33/33 lolos** (desktop + mobile, tanpa overflow) — lihat
  `web-test/smoke.py`. Putaran 8 (10 Des, gas Mad): bagian 8 "Profil
  Freelancer" — view khusus Kwitansi Kerja (daftar kwitansi satu per satu
  dari event `WorkReceipt` on-chain + ringkasan reputasi + peringatan
  "reputasi tipis" < 20 tUSD8), kontrak tidak berubah; smoke test menjadi
  **38/38 lolos**. Uji MetaMask nyata di browser + baca chain live
  masih menunggu deploy testnet.
- Hasil tes tercatat di mlflow lokal (`web-test/mlflow.db`, run
  `7df8a659d5c0486aa6fea620a5b784c9`, eksperimen `amanbayar-review-r2`).
- Demo fork lokal Aevum: **jalan penuh** — deploy, buat escrow 150 tUSD8,
  rilis milestone 1, klaim milestone 2 setelah deadline; semua tx hash tercatat.
- Deploy ke testnet asli (44005): **BELUM**. Wallet deployer testnet-only
  SUDAH dibuat 4 Des 2026: keystore terenkripsi di `keystore/aevum-deployer`
  (mode 600, password di `keystore/password.txt` mode 600), alamat
  `0xA5583BADFCa9C893FC08fcE9c2E11BC3F9a83603`, saldo tQDAY masih 0
  (belum bisa dicek via RPC dari sesi ini — POST ke rpc-test.qday.info
  ditolak kebijakan sesi, `policy_denied`). Klaim tQDAY masih mentok di 3 jalur:
  (a) faucet web resmi faucet.qday.info — TERVERIFIKASI 4 Des 16:53 WIB dari
  FAQ-nya sendiri: penerima WAJIB memegang ~0,0001 ETH / 1 USDT / 1 USDC di
  mainnet Ethereum, jadi klaim lama di README ini BENAR, bukan salah;
  (b) faucet komunitas faucet.zalalena.com/qday — tanpa login, tanpa saldo,
  tapi WAJIB lolos hCaptcha, jadi butuh live browser (bukan CLI);
  (c) faucet Discord `/faucet` — 1 tQDAY + 5 tUSD8, tanpa cek saldo mainnet
  (menurut starter kit), tapi butuh akun Discord + role Verified.
  Catatan kontradiksi: FAQ qday.io/builder-challenge bilang "No. You can claim
  tQDAY and tUSD8 from the faucet without holding any ETH or stablecoins" —
  ini BERTENTANGAN dengan FAQ faucet web-nya sendiri (terbaca segar 4 Des
  16:53 WIB) yang tetap mensyaratkan saldo mainnet; yang berlaku operasional
  adalah FAQ faucet web. Langkah berikutnya: Mad sudah memilih 5 Des 01:17 WIB
  "klaim tQDAY lewat browser sekarang" (jalur b) — klaim sedang jalan di
  browser terpisah.
- Belum daftar DoraHacks, belum submit. Demo video belum dibuat.
- KYC/payout USDT dan negara yang dikecualikan belum terverifikasi.

## Arsitektur

```
web/index.html (statis, ethers v6 di-vendor lokal di web/vendor/, MetaMask)
      │  createEscrow / release / claim / dispute / resolve / workHistory
      ▼
AmanBayar.sol ──► tUSD8 (ERC-20, 6 desimal) di Aevum testnet 44005
      │  event EscrowCreated / MilestoneReleased / MilestoneClaimed /
      │  DisputeRaised / DisputeResolved / DisputeTimedOut /
      │  EscrowCancelled / WorkReceipt
      ▼
explorer-test.qday.info (bukti on-chain)
```

## Kredit

- Pola dipelajari dari starter kit resmi Aevum (MIT,
  github.com/qday-io/aevum-starter-kit): receipt event, rel keamanan
  EIP-3009, peringatan "jangan nilai dari isPaid saja".
- Pola pemenang yang ditiru: satu alur end-to-end + bukti tx hash + angka
  nyata, seperti Brake (edycutjong) dan RelayPay (honyg143) — lihat dossier
  `../../ATM_DOSSIER.md` bagian "Aevum Builder Challenge #1 — AmanBayar".
- Lisensi: MIT.
