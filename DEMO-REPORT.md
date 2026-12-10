# DEMO-REPORT — AmanBayar (terverifikasi 4 Des 2026 ~01:40 WIB)

Semua angka di bawah ini hasil eksekusi nyata, bukan klaim. Perintah yang
dipakai tercatat supaya bisa diulang.

## Tes lokal (tanpa jaringan)

`forge test` — Foundry 1.10.1, solc 0.8.39, EVM Shanghai:

- `AmanBayarTest`: **16/16 PASS** — buat + kunci dana, rilis, rilis ganda
  revert, klaim sebelum deadline revert, klaim setelah deadline, klaim oleh
  non-freelancer revert, sengketa → putusan freelancer, sengketa → putusan
  klien, hanya arbiter yang bisa putuskan, arbiter tidak bisa mengambil dana
  (saldo arbiter 0), rilis saat sengketa revert, batal + refund penuh, batal
  setelah rilis revert, validasi create (nol/past deadline), alur penuh 2 milestone.
- `CounterTest` bawaan forge-init sudah dihapus; total suite: **18/18 PASS**
  (16 unit + 2 fork).

## Tes fork (tUSD8 ASLI di fork Aevum testnet)

`forge test --match-contract ForkDemoTest --fork-url https://rpc-test.qday.info`:

- `testForkFullFlowWithRealTUSD8`: **PASS** (gas 632.882) — buat escrow,
  saldo terkunci 150 tUSD8 terbaca dari kontrak tUSD8 asli, rilis milestone 1
  (100 tUSD8), warp +7 hari, klaim milestone 2 (50 tUSD8), saldo akhir kontrak 0.
- `testForkDisputeWithRealTUSD8`: **PASS** (gas 469.923) — sengketa lalu
  putusan ke klien, refund 100 tUSD8, saldo arbiter 0.

## Demo live di fork lokal (chain 440050, block fork ~4.791.769)

Anvil fork: `anvil --fork-url https://rpc-test.qday.info --hardfork shanghai
--chain-id 440050 --port 8555`. Akun anvil 1 (0x70997970C51812dc3A010C7d01b50e0d17dc79C8)
sudah memegang 9.027 tUSD8 di state testnet asli — jadi demo tidak butuh faucet.

| Langkah | Tx hash (fork 440050) | Gas | Status |
|---|---|---|---|
| Deploy AmanBayar → `0xf23B8c9debCdCEa2a40E81c3f6d786987069D40d` | `0x6c0636c57f24af9ef53f94b42238a636a2337d7489e3adb9f03391e0714e11d5` | 1.408.473 | sukses |
| Approve 150 tUSD8 | `0x57d5489292473d63fa1fced062aa7c1a304027fc03b2717e505bcba522d7af24` | 55.928 | sukses |
| createEscrow (100 + 50 tUSD8, deadline +1/+7 hari) | `0xb07d6da147b36e776fd55359fdcbe9a488ffdd9a09616aa90d816f90a7ad46b2` | 329.299 | sukses |
| releaseMilestone(0, 0) — klien | `0x454e3a83fff3eb44efa4297bcee2f6f00ea1f5f5fa69c549028389f9b18cea68` | 93.719 | sukses |
| claimExpired(0, 1) — freelancer, setelah warp +7 hari | `0xeb833a9c3ea957f6d7adc1b3fe90adc6c2b2895b426f060d6d5281c195f3dc77` | 84.329 | sukses |

Verifikasi akhir via `cast call` di fork:
- Saldo tUSD8 freelancer `0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC`: 150.700.000
  (150 tUSD8 dari escrow + 0,7 tUSD8 yang sudah dimiliki alamat itu di testnet).
- Saldo tUSD8 kontrak AmanBayar: 0. `escrowBalance(0)`: 0.
- `getMilestone(0,0)`: 100.000.000, deadline 1796408874, state 1 (Released).
- `getMilestone(0,1)`: 50.000.000, deadline 1796927274, state 1 (Released).
- Bytecode kontrak terverifikasi ada di alamat deploy (`cast code` tidak kosong).

## Yang BELUM jalan (jujur)

- Deploy ke Aevum testnet asli (44005): BELUM. Butuh tQDAY dari faucet.
  Update 5 Des 2026 01:17 WIB: Mad memilih "klaim tQDAY lewat browser
  sekarang" (jalur faucet komunitas) — klaim sedang jalan di browser terpisah.
  Update 4 Des 2026 16:53 WIB (riset sore): faucet web (faucet.qday.info)
  TERVERIFIKASI masih butuh alamat penerima yang memegang ~0,0001 ETH
  / 1 USDT / 1 USDC di mainnet — dibaca langsung dari FAQ faucet-nya sendiri
  (crawl segar 4 Des 09:53 UTC), jadi klaim lama di README/DEMO-REPORT ini
  BENAR, bukan salah. FAQ qday.io/builder-challenge yang bilang "No. You can
  claim tQDAY and tUSD8 from the faucet without holding any ETH or
  stablecoins" BERTENTANGAN dengan FAQ faucet web-nya sendiri; yang berlaku
  operasional adalah FAQ faucet web. Wallet deployer testnet-only SUDAH dibuat
  4 Des 2026: keystore terenkripsi di `keystore/aevum-deployer` (mode 600,
  password di `keystore/password.txt` mode 600), alamat
  `0xA5583BADFCa9C893FC08fcE9c2E11BC3F9a83603`, saldo tQDAY masih 0 (belum
  bisa dicek via RPC dari sesi ini — POST ke rpc-test.qday.info ditolak
  kebijakan sesi, `policy_denied`). Jalur klaim yang tersisa: (a) faucet
  komunitas faucet.zalalena.com/qday — tanpa login, tanpa saldo, maks 10
  klaim/hari, cooldown 60 menit, tapi WAJIB lolos hCaptcha, jadi butuh live
  browser; (b) faucet Discord `/faucet` — 1 tQDAY + 5 tUSD8, tanpa cek saldo
  mainnet menurut starter kit, tapi butuh akun Discord + role Verified.
  Perintah deploy sudah siap:
  `forge script script/Deploy.s.sol --rpc-url https://rpc-test.qday.info
  --broadcast --legacy --account aevum-deployer` — jalan begitu tQDAY masuk.
- Demo video (3 menit) belum dibuat; pendaftaran + submit DoraHacks belum dilakukan.
- Uji coba web/index.html dengan MetaMask nyata + baca chain live belum
  dilakukan — smoke test Playwright putaran 2 (19/19) hanya menguji render,
  tombol, dan penanganan error tanpa wallet; uji MetaMask nyata menunggu
  deploy testnet.

## Putaran 2 — ricek totalitas (5 Des 2026, perintah Mad: target 1–3)

Review kode menemukan 2 celah nyata, diperbaiki + dites — bukan polish kosong:

1. **Arbiter boleh jadi salah satu pihak.** `createEscrow` lama menerima
   `arbitrator == client` atau `== freelancer`. Klien yang jadi arbiter bisa
   memenangkan semua sengketanya sendiri (putuskan refund ke diri sendiri).
   Perbaikan: kontrak menolak `freelancer == client`,
   `arbitrator == client`, `arbitrator == freelancer` — 3 tes baru.
   Web UI ikut memvalidasi hal yang sama sebelum kirim transaksi.
2. **Escrow yang dibatalkan membingungkan.** Setelah `cancelEscrow`, milestone
   tetap berstatus `Locked` dan aksi release/klaim/sengketa hanya gagal dengan
   "payout failed" (dana sudah kembali ke klien). Perbaikan: guard
   `notCancelled` di release/claim/dispute/resolve dengan pesan
   "AmanBayar: escrow cancelled" — 3 tes baru. Tampilan web kini menunjukkan
   status "DIBATALKAN" di escrow yang dibatalkan.

**Tes putaran 2** (`forge test`, Foundry 1.10.1, solc 0.8.39, Shanghai):
**24/24 PASS** — 22 unit + 2 fork tUSD8 asli
(`testForkFullFlowWithRealTUSD8` gas 637.431,
`testForkDisputeWithRealTUSD8` gas 474.472; angka gas berubah sedikit dari
putaran 1 karena guard tambahan — wajar).

**Smoke test web putaran 2** (Playwright repo bank, `web-test/smoke.py`):
**19/19 lolos** — judul/tagline, 10 tombol ada (termasuk Batal baru),
input default terisi, tanpa MetaMask pesan jelas, baca escrow gagal dengan
pesan (bukan crash), buat escrow tanpa alamat ditolak ("Alamat freelancer
tidak valid"), ethers ter-vendor (tidak ada "ethers is not defined"),
mobile 390px tanpa overflow horizontal. Screenshot: `web-test/desktop.png`,
`web-test/mobile.png`. Catatan jujur: console sandbox mencatat
`ERR_INTERNET_DISCONNECTED` — itu RPC Aevum + fallback CDN yang diblokir
jaringan sandbox browser, bukan bug halaman; halaman jalan offline kecuali
baca chain (yang memang butuh RPC).

**Ethers di-vendor.** Smoke test pertama menemukan halaman mati total kalau
CDN jsdelivr tidak terjangkau ("ethers is not defined" di semua tombol).
Perbaikan: ethers 6.13.4 diunduh ke `web/vendor/ethers.min.js` (505.826 byte,
sha256 `fd66c04651929c6a37806a37e8217e6b6aac07c7e816ad478f52690b7429bc61`,
fallback CDN kalau file lokal gagal) — halaman kini jalan tanpa internet
kecuali baca chain.

**mlflow.** Hasil tes tercatat di `web-test/mlflow.db`, eksperimen
`amanbayar-review-r2`, run `7df8a659d5c0486aa6fea620a5b784c9`
(24 tes lolos, 0 gagal, smoke 19/19, gas fork di atas) — repo bank venv-ml.

## Putaran 3 — review Hermes, celah KRITIS rug-pull (6 Des 2026)

Perintah Mad 6 Des 01:06 WIB: satukan semua kekuatan (repo gudang, Hermes,
OpenClaude, opencode, consensus, arena.ai). Yang benar-benar jalan: Hermes
via Gemini (kuota reset setelah 403 pada 4 Des). Review Hermes menemukan
celah KRITIS yang dikonfirmasi dari kode (lihat `REVIEW-JALUR-LAIN.md`):
`cancelEscrow` membiarkan klien menarik SEMUA dana sepihak selama semua
milestone masih Locked — freelancer bisa kerja berminggu-minggu lalu klien
membatalkan menit sebelum rilis. Perbaikan putaran 3 (urut dampak):

1. **Tutup rug-pull — `freelancerAccept` + `approveCancel`.** Setelah
   freelancer menerima escrow, `cancelEscrow` sepihak ditolak
   ("cancel needs freelancer approval"); batal butuh persetujuan freelancer.
   Sebelum diterima, batal sepihak tetap boleh (mis. salah alamat).
   6 tes baru (terima hanya freelancer, batal sebelum terima boleh, batal
   setelah terima tanpa persetujuan ditolak + dana utuh, batal bersama boleh,
   approve hanya freelancer, terima ganda ditolak).
2. **Safe-transfer generik ala SafeERC20 tanpa library.** Helper low-level
   `_safeTransfer` / `_safeTransferFrom`: menerima returnData kosong (token
   gaya USDT lama) atau bool true. 1 tes baru dengan `MockNoReturnToken`
   (create + release jalan penuh).
3. **Cancel parsial.** `cancelEscrow` kini hanya mengembalikan milestone yang
   masih Locked; yang sudah dirilis tetap dibayar, yang disengketakan tetap
   menunggu arbiter. Escrow baru ditandai dibatalkan kalau tidak ada lagi
   sengketa terbuka. 3 tes baru (cancel setelah rilis hanya refund sisa,
   cancel dengan sengketa terbuka — escrow tetap aktif + arbiter masih bisa
   memutus, cancel tanpa Locked tersisa ditolak).
4. **Fee arbiter opsional di `createEscrow`.** Parameter baru
   `arbitratorFeeBps` (0–1000, maks 10%), dipotong dari milestone yang
   disengketakan saat arbiter memutus, dibayar ke arbiter lewat event
   `ArbitratorFeePaid`. 3 tes baru (fee 5% ke freelancer, fee 5% ke refund,
   fee > 1000 ditolak).
5. **UI milestone dinamis + status pending.** Aksi per milestone kini
   dirender dari `milestoneCount` on-chain (bagian 5 di web), bukan 2 tombol
   hardcode; tombol Terima / Setujui batal + input fee arbiter ditambahkan;
   tiap tombol menampilkan "⏳ Menunggu transaksi…" dan nonaktif selama
   transaksi pending (anti double-click MetaMask). Validasi deadline kini
   bilangan bulat (hari pecahan ditolak).
6. **Aturan sengketa pasca-deadline.** Sengketa yang dibuka SETELAH deadline
   tidak memblokir `claimExpired` (klien tidak bisa front-run klaim);
   sengketa yang dibuka SEBELUM deadline tetap memblokir dan harus diputus
   arbiter. Implementasi: `disputeRaisedAt` per milestone. Keputusan desain
   + alasan lengkap di README ("Keputusan desain: sengketa pasca-deadline").
   2 tes baru.
7. **Fee-on-transfer ditolak di funding.** `createEscrow` mengukur saldo
   yang benar-benar masuk; token yang memotong fee ditolak
   ("fee-on-transfer token") supaya kontrak tidak kekurangan dana di payout
   terakhir. 1 tes baru dengan `MockFeeToken` (fee 1%).

**Tes putaran 3** (`forge test`, Foundry 1.10.1, solc 0.8.39, Shanghai):
**39/39 PASS** — 37 unit + 2 fork tUSD8 asli
(`testForkFullFlowWithRealTUSD8` gas 650.310,
`testForkDisputeWithRealTUSD8` gas 511.539; gas naik sedikit dari putaran 2
karena guard + field baru — wajar). 15 tes baru putaran 3, 0 tes lama yang
dihapus (1 tes diubah semantiknya: `testCancelAfterReleaseReverts` →
`testCancelAfterReleaseRefundsOnlyLocked`, karena cancel kini parsial).

**Smoke test web putaran 3** (Playwright repo bank, `web-test/smoke.py`):
**23/23 lolos** — semua cek putaran 2 + tombol Terima / Setujui batal,
input fee arbiter, area aksi dinamis `#dynActions`. Screenshot diperbarui:
`web-test/desktop.png`, `web-test/mobile.png`. Console sandbox tetap mencatat
`ERR_INTERNET_DISCONNECTED` (RPC Aevum + fallback CDN diblokir jaringan
sandbox — bukan bug halaman).

**mlflow putaran 3.** Hasil tercatat di `web-test/mlflow.db`, eksperimen
`amanbayar-review-r3`, run `40e7c8b03d82418d909c3aea7194f326`
(39 tes lolos, 0 gagal, smoke 23/23, gas fork di atas) — repo bank venv-ml.

**Catatan verifikasi putaran 3.** Temuan Hermes soal ERC-20 tanpa return bool
sudah TEREDAM untuk tUSD8 asli (demo fork memakai tUSD8 asli — semua transfer
sukses, jadi tUSD8 mengembalikan bool), tapi safe-transfer tetap dipasang
supaya kontrak aman kalau juri menguji dengan token lain. Skor Hermes
~77/100 (koreksi jujur penulis review: ~79–80/100 setelah koreksi ERC20)
vs self-review putaran 2 ~85,5/100 — self-score dinilai inflated, terutama
karena lubang rug-pull belum dinilai. Putaran 3 ini menutup lubang itu.

## Putaran 4 — bedah juara, lompatan "Kwitansi Kerja" (6 Des 2026, malam)

Bedah juara R4 (`BEDAH-JUARA-R4.md`): koreksi besar — klaim dossier "escrow
milestone belum diambil peserta terlihat mana pun" SALAH. Sensus Aevum
Clearing House atas 169 repo publik: Escrow 44, Invoices 74, Spend caps ~40.
AmanBayar satu dari ~44 escrow, bukan satu-satunya. Lima terkuat: Aevum Pay,
Aevum Clearing House, Brake, Parapet, RelayPay. Skor jujur lapangan ~78,5/100
(bukan self 88,5). SATU lompatan (bukan variasi): **"Kwitansi Kerja"** —
escrow berubah dari brankas menjadi mesin yang membangun reputasi portabel
freelancer. Pendukung wajib: korpus hostile (pola Parapet), Slither +
invariant + CI, flowchart + roadmap di README.

**Yang dibangun putaran 4 (urut dampak):**

1. **Kwitansi Kerja — event `WorkReceipt` + view `workHistory`.**
   Setiap milestone yang dibayar ke freelancer (rilis / klaim / putusan
   sengketa untuk freelancer) menulis kwitansi: `(escrowId, index,
   freelancer, client, amount, onTime, disputed)`. Penghitung per freelancer
   di `workStats` — hanya kontrak yang bisa menulis, hanya saat dana
   benar-benar pindah. `onTime` = dana cair pada/sebelum deadline milestone;
   klaim pasca-deadline selalu `onTime = false` (keterlambatan klien yang
   hilang — sengketa dicatat terpisah, bukan menyalahkan freelancer).
   Refund ke klien TIDAK menulis kwitansi. Panel web bagian 6 "Reputasi
   freelancer" membaca `workHistory` on-chain SEBELUM klien mengunci dana.
   Skrip re-run dari chain: `script/Receipts.s.sol` + `script/ReceiptsClaim.s.sol`.
   6 tes baru (rilis, klaim telat, sengketa-diputus-freelancer, tanpa kwitansi
   saat refund, akumulasi antar escrow, workHistory nol untuk alamat asing)
   + 2 assertion fork (alur penuh: 2 kwitansi, 150 tUSD8, 1 tepat waktu;
   sengketa-diputus-klien: 0 kwitansi).
2. **Korpus hostile "Coba Bobol AmanBayar"** (`test/Hostile.t.sol`,
   7 serangan yang sudah dikenal, re-run `forge test --match-contract
   HostileTest`): (a) cancel setelah accept, (b) front-run klaim dengan
   sengketa pasca-deadline, (c) arbiter = klien, (d) rilis ganda, (e) klaim
   sebelum deadline, (f) token tanpa return bool, (g) token fee-on-transfer.
   Semua 7 DITOLAK (log: "HOSTILE …: DITOLAK"). Ringkasan di web bagian 7.
3. **Slither 0.11.6** (venv `repos-baru/venv-slither`): 13 temuan, semua
   INFO, 0 HIGH/MEDIUM — triage lengkap di `SECURITY.md` (reentrancy:
   false positive / benign karena `nonReentrant` + state diubah sebelum
   transfer; uninitialized-local: false positive bawaan Solidity;
   timestamp + low-level-calls: by design). Ini BUKAN audit.
4. **Tes invariant** (`test/AmanBayarInvariant.t.sol`, handler acak 8 aksi):
   4 invariant — kontrak tidak pernah kekurangan dana, kwitansi == payout,
   jumlah kwitansi == milestone dibayar, dana kekal. Config
   `[invariant] runs = 64, depth = 100` di `foundry.toml` (campaign penuh
   256 run memakan 76 detik; campaign 64 run cukup dan `forge test` total
   tetap ~7,5 detik).
5. **CI** (`.github/workflows/ci.yml`): `forge test` + Slither di setiap
   push — aktif begitu repo GitHub ada (saat ini repo belum bisa dibuat,
   lihat Status di README).
6. **Flowchart + roadmap di README** (arsitektur end-to-end + rencana jujur
   sampai Demo Day 15 Des + mainnet di luar challenge).
7. **Dossier dikoreksi** (`~/workspace/emmi/dorahacks/ATM_DOSSIER.md` bagian
   Aevum): klaim escrow-unik dihapus; 5 nama baru (Aevum Pay, Aevum Clearing
   House, Parapet, AevumGuard, SurePay) dengan bukti singkat per nama.

**Tes putaran 4** (`forge test`, Foundry 1.10.1, solc 0.8.39, Shanghai):
**53/53 PASS** — 43 unit + 7 hostile + 2 fork tUSD8 asli + 1 invariant
(`testForkFullFlowWithRealTUSD8` gas 760.132,
`testForkDisputeWithRealTUSD8` gas 527.971; gas naik dari putaran 3 karena
penulisan kwitansi — wajar). 6 tes unit baru + 1 file hostile baru + 1 file
invariant baru; 0 tes lama dihapus.

**Smoke test web putaran 4** (Playwright repo bank, `web-test/smoke.py`):
**27/27 lolos** — semua cek putaran 3 + panel reputasi ada, daftar 7 serangan
hostile ada, cek reputasi tanpa RPC gagal dengan pesan jelas (bukan crash),
alamat freelancer tidak valid ditolak dengan pesan jelas. Console sandbox
tetap mencatat `ERR_INTERNET_DISCONNECTED` (RPC Aevum + fallback CDN diblokir
jaringan sandbox — bukan bug halaman).

**Re-run kwitansi dari chain (fork lokal 440050, tUSD8 asli).** Langkah 1
(`script/Receipts.s.sol`, broadcast sukses): deploy `0xf23B8c9debCdCEa2a40E81c3f6d786987069D40d`,
escrow 0, rilis milestone 1 → workHistory (1, 100000000, 1, 0).
Langkah 2 (`cast rpc evm_increaseTime 604801` + `evm_mine`, lalu
`script/ReceiptsClaim.s.sol` dengan `AMANBAYAR_ADDR`, broadcast sukses):
klaim milestone 2 → workHistory akhir (2, 150000000, 1, 0) — 2 milestone
selesai, 150 tUSD8 dibayar, 1 tepat waktu, 0 sengketa. Catatan jujur:
percobaan pertama skrip satu-langkah GAGAL di broadcast ("Simulated
execution failed" — `claimExpired` revert "deadline not passed") karena
`vm.warp` tidak berlaku untuk transaksi broadcast; skrip dipecah dua langkah
dengan majuan waktu anvil manual, dan keduanya kini sukses on-chain.

**Alat putaran 4 — jujur.** OpenCode sempat menambahkan event `WorkReceipt`
lalu GAGAL di tengah jalan: (a) beberapa edit gagal karena oldString berisi
prefix nomor baris yang tidak ada di file (sisa "81:"–"89:" sempat merusak
kompilasi — diperbaiki manual), (b) kuota gratis Gemini habis (HTTP 429,
limit 20/hari, retry ~15 jam) sehingga OpenCode berhenti di tugas 1 dari 5.
Semua sisa pekerjaan (kontrak, tes, hostile, invariant, Slither, skrip,
web, smoke, dokumen) dikerjakan + diverifikasi manual oleh agen, bukan oleh
OpenCode. **Review independen Hermes putaran 4 BELUM jalan** — Hermes memakai
kunci Gemini yang sama, kuota habis (429) sampai ~15:00 WIB 7 Des; akan
dijalankan setelah reset dan hasilnya dicatat di sini (tidak dipalsukan).

**mlflow putaran 4.** Hasil tercatat di `web-test/mlflow.db`, eksperimen
`amanbayar-review-r4`, run `05f32eab951f416583746a55e2808bea` (53 tes lolos, 0 gagal, smoke 27/27,
gas fork di atas) — repo bank venv-ml.

## Putaran 5 — 3 temuan Hermes putaran 4 ditutup (8 Des 2026, ~01:00–02:00 WIB)

Review independen Hermes putaran 4 (`REVIEW-HERMES-R4.md`, 7 Des ~15:15 WIB)
menilai skor diri putaran 4 ~90,5/100 sedikit inflated — koreksi jujur
**~87,0/100** — dan menemukan 3 temuan baru (0 Kritis/High). Putaran 5
menutup ketiganya, 1 temuan = 1 siklus hill-climbing (protokol
`~/workspace/emmi/dorahacks/PROTOKOL_EKSEKUSI_BOUNTY.md` fase 3: ubah
1 variabel per siklus, uji, simpan kalau naik). Dikerjakan manual oleh
agen — OpenCode tidak dipakai (pelajaran putaran 4: OpenCode hanya
menyelesaikan 1 dari ~10 edit dan kuota Gemini adalah satu titik gagal
bersama dengan Hermes; tidak ada review Hermes putaran 5 yang dikarang —
Hermes putaran 5 belum jalan, lihat rubrik).

**Siklus 1 — reputation pumping (MEDIUM/LOW, Hermes 3.1).** Konstanta baru
`MIN_RECEIPT_AMOUNT = 10_000000` (10 tUSD8): hanya milestone >= 10 tUSD8
yang menulis Kwitansi Kerja; debu tetap dibayar normal tapi tanpa kwitansi
(tidak ada penghitung, tidak ada event). `totalPaid` kini jumlah nilai
kwitansi (berbobot nilai), view baru `avgReceiptValue` mengembalikan
rata-rata nilai per kwitansi. 5 tes baru (debu tidak tercatat, tepat ambang
tercatat, campuran debu+besar, rata-rata, serangan pumping 20 milestone
debu → completed tetap 0). Handler invariant diperbarui: hanya payout yang
dikwitansikan yang dilacak. Tes setelah siklus: 53 → **58/58 lolos**.

**Siklus 2 — arbiter deadlock (MEDIUM, Hermes 3.2).** Fungsi baru
`claimDisputeTimeout` + event `DisputeTimedOut` + konstanta
`DISPUTE_TIMEOUT = 14 days`: freelancer bisa klaim penuh (tanpa fee)
kalau KEDUA syarat terpenuhi — deadline milestone lewat DAN >= 14 hari
sejak sengketa dibuka — jadi arbiter selalu mendapat minimal 14 hari.
Pilihan desain (dijelaskan di README): freelancer yang klaim, bukan
refund ke klien, karena sengketa mengandaikan pekerjaan sudah diserahkan,
default kontrak untuk pihak yang hilang adalah membayar pekerja, dan
refund-pada-timeout justru membuka griefing sebaliknya (klien menunjuk
arbiter kawan yang sengaja diam). 5 tes unit baru + 1 skenario korpus
hostile (`testHostileArbitratorDisappears` — korpus kini 8 serangan).
Tes setelah siklus: 58 → **64/64 lolos**.

**Siklus 3 — fee rounding (LOW, Hermes 3.3).** Helper baru
`_arbitratorFee` memakai pembulatan ke atas (ceiling division):
fee = `(amount * bps + 9999) / 10000` — fee >= 1 unit kapan pun feeBps > 0,
tetap 0 kalau feeBps == 0, fee yang sudah bulat tidak berubah. 4 tes baru
(500 unit @ 10 bps → fee 1, freelancer 499; sama untuk refund; fee bulat
2,5 tUSD8 tidak berubah; feeBps 0 tetap 0). Tes setelah siklus: 64 →
**68/68 lolos**.

**Tes putaran 5** (`forge test`, Foundry 1.10.1, solc 0.8.39, Shanghai):
**68/68 PASS** — 57 unit + 8 hostile + 2 fork tUSD8 asli + 1 invariant
(`testForkFullFlowWithRealTUSD8` gas 760.379,
`testForkDisputeWithRealTUSD8` gas 528.106; gas nyaris sama dengan putaran
4 karena 3 perbaikan ini hampir tidak menambah penulisan storage — ambang
hanya satu perbandingan, timeout satu fungsi baru, fee satu pembagian).
15 tes baru putaran 5, 0 tes lama dihapus.

**Smoke test web putaran 5** (Playwright repo bank, `web-test/smoke.py`):
**29/29 lolos** — semua cek putaran 4 + tombol `#timeoutDispute` ada,
daftar korpus hostile 8 item, bagian 6 menyebut ambang minimum 10 tUSD8.
Panel reputasi kini menampilkan rata-rata nilai per kwitansi +
peringatan "reputasi tipis" kalau rata-rata < 20 tUSD8 (2x ambang).
Console sandbox tetap mencatat `ERR_INTERNET_DISCONNECTED` (RPC Aevum +
fallback CDN diblokir jaringan sandbox — bukan bug halaman).

**Slither putaran 5.** Dijalankan ulang 8 Des 2026 (venv
`repos-baru/venv-slither`, 0.11.6): **16 temuan, semua INFO, 0 HIGH/MEDIUM**
— triage lengkap di `SECURITY.md` (baru: `too-many-digits` untuk literal
`10_000000` — false positive, underscore disengaja; `reentrancy-benign` +
`timestamp` kini juga mencakup `claimDisputeTimeout` dengan pola yang sama
seperti `claimExpired`). Output mentah: `SECURITY-slither-raw-r5.txt`.

**mlflow putaran 5.** Hasil tercatat di `web-test/mlflow.db`, eksperimen
`amanbayar-review-r5`, run `4363c6f35c1f4fccac7b8e4110810303` (68 tes lolos,
0 gagal, smoke 29/29, gas fork di atas) — repo bank venv-ml.

## Putaran 6 — 2 rekomendasi Hermes putaran 5 dikerjakan (8 Des 2026, ~18:00–19:00 WIB)

Review independen Hermes putaran 5 (`REVIEW-HERMES-R5.md`, 8 Des ~15:15 WIB)
menilai skor diri putaran 5 ~88,0/100 FAIR — koreksi jujur **~87,5/100** —
dan memberi 3 rekomendasi sebelum submit 11 Des (deploy testnet tetap
blokir Mad; 2 rekomendasi kode dikerjakan di putaran ini, 1 rekomendasi =
1 siklus hill-climbing, protokol `~/workspace/emmi/dorahacks/PROTOKOL_EKSEKUSI_BOUNTY.md`
fase 3: ubah 1 variabel per siklus, uji, simpan kalau naik). Dikerjakan
manual oleh agen — OpenCode/Hermes tidak dipakai (tidak ada review Hermes
putaran 6 yang dikarang; Hermes putaran 6 bisa dijadwalkan setelah kuota
reset ~15:00 WIB 9 Des untuk mengoreksi self-review ini).

**Siklus 1 — minimum milestone (rekomendasi Hermes R5 #2).** Konstanta baru
`MIN_MILESTONE_AMOUNT = 1_000000` (1 tUSD8, 6 desimal): `createEscrow`
menolak milestone < 1 tUSD8 dengan pesan "milestone below minimum" — satu
milestone debu menolak seluruh escrow. Ambang 1 (bukan 10) supaya escrow
kecil yang sah tetap bisa dibuat: milestone 1–9 tUSD8 dibayar normal,
hanya kwitansinya yang tidak tercatat (ambang kwitansi putaran 5 tidak
berubah). 4 tes baru (0,5 tUSD8 ditolak, 1 tUSD8 diterima, 10 tUSD8 tetap
diterima + kwitansi, 1 debu di antara yang besar menolak seluruh escrow).
Tes pumping putaran 5 ditulis ulang: 20 milestone debu kini ditolak di
create, bukan dirilis tanpa kwitansi. Efek samping: 3 tes fee putaran 5
yang memakai milestone 500 unit dipindah ke milestone minimum yang bisa
dibuat (1_000001 unit @ 10 bps → fee 1001, bukan 1000 — pembulatan ke atas
tetap terbukti di ambang minimum). Catatan jujur: hitungan 68 → 72 setelah
siklus 1 TIDAK dieksekusi terpisah — 3 tes fee yang diubah di siklus 1
sudah memanggil `acceptArbitration` (fungsi siklus 2), jadi kompilasi butuh
kedua siklus; verifikasi gabungan di akhir putaran: 80/80. Hitungan bersih
siklus 1 adalah +4 tes baru (68 → 72 secara aritmetika), bukan hasil run.

**Siklus 2 — arbitratorAccept (rekomendasi Hermes R5 #3).** Fungsi baru
`acceptArbitration` + event `ArbitrationAccepted` + flag
`arbitratorAccepted` di struct Escrow: arbiter harus menerima peran secara
eksplisit sebelum sengketa bisa dibuka (`raiseDispute`) dan sebelum arbiter
bisa dibayar fee (`resolveDispute` memeriksa juga — pertahanan lapis kedua).
Sebelum accept, rilis / klaim / batal tetap jalan — hanya arbitrase yang
terkunci, supaya escrow yang arbiternya tidak merespons bukan jalan buntu
(klien bisa batalkan + refund penuh, lalu buat escrow baru dengan arbiter
responsif). 7 tes unit baru (sengketa sebelum accept ditolak klien maupun
freelancer, alur sengketa normal jalan setelah accept + event, bukan-arbiter
tidak bisa accept, accept ganda ditolak, resolve sebelum accept ditolak,
rilis + klaim tetap jalan sebelum accept, batal + refund tetap jalan sebelum
accept) + 1 skenario korpus hostile
(`testHostileDisputeToUnresponsiveArbitrator` — korpus kini 9 serangan) +
handler invariant mendapat aksi `acceptArb` supaya fuzzer menjangkau jalur
sengketa. Semua tes sengketa lama (18 situs `raiseDispute`) mendapat
`_acceptArb(id)` sebelum sengketa — kecuali `testDisputeAfterCancelReverts`
(escrow dibatalkan: accept sendiri revert, modifier `notCancelled` sudah
cukup) dan tes yang memang menguji penolakan sebelum accept. Verifikasi
gabungan kedua siklus: **80/80 lolos** (lihat "Tes putaran 6" di bawah).

**Jebakan siklus 2 (lesson HARNESS2 #9).** Percobaan pertama menyisipkan
`_acceptArb(id)` SETELAH `vm.prank(client)` yang mendahului `raiseDispute` —
18 tes gagal sekaligus ("cannot overwrite a prank until it is applied at
least once"): prank yang belum diterapkan tidak boleh ditimpa prank lain.
Perbaikan: helper prank harus dipanggil SEBELUM baris `vm.prank` berikutnya,
dan satu situs (`testDisputeTimeoutBeforeDeadlineReverts`, createEscrow
inline) sempat kena sisipan ganda karena jendela lookahead 3 baris menjangkau
`raiseDispute` lewat `createEscrow` — jendela dipersempit ke 2 baris.
Verifikasi akhir: 80/80 hijau, 0 gagal.

**Tes putaran 6** (`forge test`, Foundry 1.10.1, solc 0.8.39, Shanghai):
**80/80 PASS** — 68 unit + 9 hostile + 2 fork tUSD8 asli + 1 invariant
(`testForkFullFlowWithRealTUSD8` gas 760.549,
`testForkDisputeWithRealTUSD8` gas 579.235; gas sengketa naik dari 528.106
karena satu transaksi `acceptArbitration` tambahan — wajar; gas alur penuh
nyaris sama). 12 tes baru putaran 6, 0 tes lama dihapus (1 ditulis ulang:
pumping), 3 tes fee disesuaikan ke ambang minimum.

**Smoke test web putaran 6** (Playwright repo bank, `web-test/smoke.py`):
**33/33 lolos** — semua cek putaran 5 + tombol `#acceptArb` ada, bagian 3
menyebut milestone minimum 1 tUSD8, bagian 4 menyebut arbiter harus
menerima peran, klik terima arbitrase tanpa MetaMask gagal dengan pesan
jelas, daftar korpus hostile 9 item. Console sandbox tetap mencatat
`ERR_INTERNET_DISCONNECTED` (RPC Aevum + fallback CDN diblokir jaringan
sandbox — bukan bug halaman).

**Slither putaran 6.** Dijalankan ulang 8 Des 2026 (venv
`repos-baru/venv-slither`, 0.11.6): **17 temuan, semua INFO, 0 HIGH/MEDIUM**
— triage lengkap di `SECURITY.md` (baru vs putaran 5: +1 `too-many-digits`
untuk literal `MIN_MILESTONE_AMOUNT = 1_000000` — false positive yang sama
seperti `MIN_RECEIPT_AMOUNT`; `acceptArbitration` tidak memunculkan temuan
baru sama sekali). Output mentah: `SECURITY-slither-raw-r6.txt`.

**Skrip demo putaran 6.** `script/Demo.s.sol` kini memanggil
`acceptArbitration` setelah `createEscrow` (broadcast sebagai arbiter,
kunci anvil akun 3 terverifikasi via `cast wallet address` →
0x90F79bf6EB2c4f870365E785982E1f101E93b906); `test/ForkDemo.t.sol`
(`testForkDisputeWithRealTUSD8`) ikut memanggil accept sebelum sengketa.
`script/Receipts{s,Claim}.s.sol` tidak berubah (alur rilis + klaim tidak
butuh accept arbiter).

## Putaran 7 — freelancer/arbiter != address(this) (8 Des 2026, ~21:00 WIB)

Temuan LOW probe penulis R5 §3.1 + §3.3 (bukan syarat submit, tapi murah
dan menutup satu-satunya jalur dana terkunci selamanya yang tersisa).
Dikerjakan manual oleh agen — 1 siklus hill-climbing, protokol
`~/workspace/emmi/dorahacks/PROTOKOL_EKSEKUSI_BOUNTY.md` fase 3.
Review Hermes putaran 6 sudah dijadwalkan setelah kuota reset ~15:00 WIB
9 Des untuk mengoreksi self-review putaran 6; review Hermes putaran 7
tidak dijadwalkan terpisah — temuan ini sudah diprobe penulis R5 dan
ditutup dengan tes, dan Hermes putaran 6 akan menilai putaran 7 sekalian
kalau sudah jalan saat itu (tidak dikarang).

**Siklus 1 — dua `require` di `createEscrow`.** `freelancer ==
address(this)` ditolak ("freelancer is contract") dan `arbitrator ==
address(this)` ditolak ("arbitrator is contract") — satu pola yang sama
menutup keduanya. Alasan: payout ke alamat kontrak terkunci selamanya
(kontrak tidak punya fungsi sweep/fallback), dan arbiter yang adalah
kontrak tidak bisa memanggil `resolveDispute` (sengketa hanya selesai
lewat timeout deadline + 14 hari). Token = `address(this)` TIDAK perlu
dicek: call transfer ke kontrak tanpa fallback gagal dengan sendirinya,
jadi `createEscrow` revert tanpa require tambahan. 4 tes unit baru
(freelancer = kontrak ditolak + saldo kontrak 0, arbiter = kontrak
ditolak + saldo kontrak 0, escrow normal tetap jalan penuh, alur sengketa
+ resolve tetap jalan + kwitansi tercatat) + 1 skenario korpus hostile
(`testHostilePartyIsContractItself` — korpus kini 10 serangan). 0 tes
lama dihapus, 0 tes lama diubah. Web bagian 7 diperbarui (daftar korpus
10 serangan) + smoke.py diperbarui (cek jumlah item 9 → 10).

**Hasil akhir putaran 7.** `forge test`: **85/85 lolos** (72 unit + 10
hostile + 2 fork tUSD8 asli + 1 invariant), 0 gagal — naik dari 80/80
putaran 6. Fork gas: alur penuh 760.629 (R6: 760.549), sengketa 579.315
(R6: 579.235) — naik tipis, wajar (2 require tambahan di createEscrow).

**Smoke test web putaran 7** (Playwright repo bank, `web-test/smoke.py`):
**33/33 lolos** — semua cek putaran 6 + daftar korpus hostile kini 10
item. Console sandbox tetap mencatat `ERR_INTERNET_DISCONNECTED` (RPC
Aevum + fallback CDN diblokir jaringan sandbox — bukan bug halaman).

**Slither putaran 7.** Dijalankan ulang 8 Des 2026 (venv
`repos-baru/venv-slither`, 0.11.6): **17 temuan, semua INFO, 0
HIGH/MEDIUM** — triage lengkap di `SECURITY.md` (set detektor SAMA
dengan putaran 6, tidak ada detektor baru, tidak ada temuan baru: 2
require baru tidak memunculkan temuan apa pun). Output mentah:
`SECURITY-slither-raw-r7.txt`. Catatan jujur: perintah pertama gagal
karena flag `--evm-version` bukan flag Slither (bukan bug kontrak);
perintah kedua gagal karena `forge` tidak ada di PATH shell (tambah
`~/.foundry/bin`); perintah ketiga jalan dan analisis lengkap — baris
akhir file mentah: "17 result(s) found". Exit code wrapper 255 dicatat,
bukan disembunyikan — analisisnya sendiri lengkap (6 blok detektor +
baris ringkasan).

## Putaran 8 — halaman Freelancer Profile (10 Des 2026, ~06:45–07:00 WIB)

Rekomendasi opsional Hermes putaran 6 §4.3 (bukan temuan, bukan syarat
submit) — dikerjakan setelah gas Mad 10 Des 06:44 WIB, 1 siklus
hill-climbing, protokol `~/workspace/emmi/dorahacks/PROTOKOL_EKSEKUSI_BOUNTY.md`
fase 3. Dikerjakan manual oleh agen — kuota Gemini tidak dipakai sama
sekali di putaran ini, jadi tidak ada 429 yang perlu dicatat.

**Siklus 1 — view "Profil Freelancer" (bagian 8, web saja).** Kontrak
TIDAK berubah. `web/index.html` mendapat kartu baru "8. Profil
Freelancer — Kwitansi Kerja (baca saja)": input alamat freelancer +
tombol "Lihat profil freelancer" + tampilan `#profileView`. Tampilan
hanya berisi Kwitansi Kerja: (a) daftar kwitansi satu per satu dari
event `WorkReceipt` on-chain — difilter per freelancer (topic ke-3,
`c.filters.WorkReceipt(null, null, free)`), diurutkan dari yang terlama,
tanggal selesai = timestamp blok event (di-cache per nomor blok) —
tiap baris: escrow/milestone, jumlah tUSD8, tanggal selesai, klien
(disingkat), status tepat waktu / telat (klaim pasca-deadline) / sempat
disengketakan; (b) ringkasan reputasi dari `workHistory` +
`avgReceiptValue` (jumlah kwitansi, total dibayar, rata-rata nilai per
kwitansi, tepat waktu, sempat disengketakan); (c) peringatan "Reputasi
tipis" kalau rata-rata nilai per kwitansi < 20 tUSD8 (2× ambang minimum
10 tUSD8, konsisten dengan peringatan bagian 6 putaran 5); (d) pesan
"Belum ada Kwitansi Kerja" kalau daftar kosong. Event `WorkReceipt`
ditambahkan ke ABI halaman; bagian 6 kini merujuk ke bagian 8.
Gaya konsisten dengan halaman yang sudah ada (satu halaman, vendor
ethers lokal, tanpa CDN wajib; view hanya baca, tanpa wallet).

**Hasil akhir putaran 8.** `forge test`: **85/85 lolos** (72 unit + 10
hostile + 2 fork tUSD8 asli + 1 invariant), 0 gagal — TETAP SAMA seperti
putaran 7, membuktikan kontrak tidak tersentuh. Fork gas identik:
alur penuh 760.629, sengketa 579.315 (sama persis dengan putaran 7).

**Smoke test web putaran 8** (Playwright repo bank, `web-test/smoke.py`):
**38/38 lolos** — 33 cek lama + 5 cek baru (elemen bagian 8 ada,
teks "Profil Freelancer" + "reputasi tipis" + "20 tUSD8" ada, lihat
profil tanpa RPC gagal dengan pesan "Gagal membaca profil" bukan crash,
alamat tidak valid ditolak dengan pesan jelas, bagian 8 terbaca di
mobile). Console sandbox tetap mencatat `ERR_INTERNET_DISCONNECTED`
(RPC Aevum + fallback CDN diblokir jaringan sandbox — bukan bug halaman).

**Slither putaran 8.** TIDAK dijalankan ulang — kontrak tidak berubah
satu baris pun (dibuktikan forge 85/85 + gas fork identik); triage
Slither putaran 7 (17 INFO / 0 HIGH/MEDIUM) tetap berlaku.

**Skor putaran 8.** Self-review **~88,0/100, TIDAK NAIK** dari putaran
6/7 (baseline Hermes R6 ~88,0) — tujuh kriteria TETAP di angka Hermes;
lihat `rubrik-aevum.md` bagian "Putaran 8". Review Hermes putaran 7
dijadwalkan 10 Des ~15:05 WIB (cron `hermes-review-r7-aevum`) dan akan
menilai putaran 8 sekalian; tidak ada review yang dikarang.
