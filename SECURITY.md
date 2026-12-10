# SECURITY — AmanBayar (jujur: static analysis + invariant, BUKAN audit)

Analisis statis dijalankan 6 Des 2026 (putaran 4) dengan Slither 0.11.6
(`repos-baru/venv-slither`) terhadap `src/AmanBayar.sol` (solc 0.8.39,
Shanghai). Output mentah: `SECURITY-slither-raw.txt`. Hasil: **13 temuan,
semua INFO — tidak ada HIGH/MEDIUM**. Triage tiap temuan di bawah. Ini
BUKAN audit profesional; jangan klaim "diaudit".

**Dijalankan ulang 8 Des 2026 (putaran 5)** setelah 3 perbaikan Hermes R4
(ambang kwitansi, dispute timeout, fee round-up). Output mentah:
`SECURITY-slither-raw-r5.txt`. Hasil: **16 temuan, semua INFO — tetap
tidak ada HIGH/MEDIUM**. Tambahan vs putaran 4: +1 detektor baru
(`too-many-digits`, lihat triage 6) dan +1 temuan di `reentrancy-benign`
dan `timestamp` untuk fungsi baru `claimDisputeTimeout` (pola yang sama
dengan fungsi klaim lain — lihat triage 3–4).

**Dijalankan ulang 8 Des 2026 (putaran 6)** setelah 2 rekomendasi Hermes R5
(milestone minimum 1 tUSD8, `acceptArbitration`). Output mentah:
`SECURITY-slither-raw-r6.txt`. Hasil: **17 temuan, semua INFO — tetap
tidak ada HIGH/MEDIUM**. Tambahan vs putaran 5: +1 temuan `too-many-digits`
untuk literal baru `MIN_MILESTONE_AMOUNT = 1_000000` (false positive yang
sama seperti `MIN_RECEIPT_AMOUNT` — lihat triage 6). `acceptArbitration`
tidak memunculkan temuan baru sama sekali: tanpa external call, tanpa
`block.timestamp`, hanya tulis satu bool + event. Enam detektor yang sama
seperti putaran 5, tidak ada detektor baru.

**Dijalankan ulang 8 Des 2026 (putaran 7)** setelah 2 `require` baru
(freelancer/arbiter != address(this)). Output mentah:
`SECURITY-slither-raw-r7.txt`. Hasil: **17 temuan, semua INFO — tetap
tidak ada HIGH/MEDIUM**. Tidak ada temuan baru sama sekali vs putaran 6:
set detektor yang sama (6 detektor), 2 require baru tidak memunculkan
temuan apa pun. Catatan jujur soal eksekusi: perintah pertama gagal
karena flag `--evm-version` bukan flag Slither; kedua gagal karena
`forge` tidak ada di PATH shell (ditambah `~/.foundry/bin`); ketiga
jalan dan analisis lengkap (baris akhir file mentah: "17 result(s)
found"). Exit code wrapper 255 dicatat di sini, bukan disembunyikan —
analisisnya sendiri lengkap.

## Triage (13 temuan, 5 detektor)

### 1. reentrancy-balance — `createEscrow` (1 temuan): FALSE POSITIVE
Slither khawatir `received` (saldo sesudah `transferFrom`) basi kalau token
melakukan reentrancy. Tidak bisa terjadi: `createEscrow` memakai modifier
`nonReentrant` (`_locked` = 2 selama call), jadi token jahat tidak bisa
masuk kembali ke kontrak di tengah transfer. Pembacaan saldo sebelum/sesudah
transfer dalam satu call yang terkunci adalah pola fee-on-transfer guard
yang disengaja. Tidak ada perubahan kode.

### 2. uninitialized-local (3 temuan): FALSE POSITIVE (bawaan bahasa)
`total` di `createEscrow`, `refund` dan `hasDisputed` di `cancelEscrow`
dilaporkan "never initialized" — di Solidity, `uint256`/`bool` lokal
otomatis bernilai 0/false. Tidak ada jalur yang membaca nilai sampah.
Tidak ada perubahan kode.

### 3. reentrancy-benign — `releaseMilestone`, `claimExpired`, `resolveDispute` (3 temuan): BENIGN
Slither mencatat state ditulis setelah external call: itu `_recordReceipt`
(Kwitansi Kerja) yang menambah penghitung `workStats` + emit event.
Aman karena (a) status milestone diubah menjadi Released SEBELUM transfer
(checks-effects-interactions), jadi re-entry tidak bisa membayar dua kali;
(b) semua tiga fungsi memakai `nonReentrant`; (c) penghitung kwitansi hanya
menambah angka reputasi, tidak menggerakkan dana. Tidak ada perubahan kode.

### 4. timestamp (4 temuan): BY DESIGN
`block.timestamp` dipakai untuk membandingkan deadline — itu justru produknya
(escrow milestone dengan deadline). Manipulasi timestamp oleh miner dalam
hitungan detik tidak mengubah semantik milestone berdurasi hari. Aturan
sengketa pasca-deadline (`disputeRaisedAt > deadline`) memakai perbandingan
yang sama dan dites (`testLateDisputeDoesNotBlockClaim`,
`testDisputeBeforeDeadlineStillBlocksClaim`).

### 5. low-level-calls (2 temuan): BY DESIGN
`token.call(...)` di `_safeTransfer`/`_safeTransferFrom` adalah helper
gaya SafeERC20 tanpa library (sengaja: supaya token yang tidak
mengembalikan bool — gaya USDT lama — tetap jalan). Return data diperiksa:
call harus sukses DAN (tanpa data ATAU bool true). Dites dengan
`MockNoReturnToken` dan `MockFeeToken`.

### 6. too-many-digits (2 temuan, putaran 5 + 6): FALSE POSITIVE
`MIN_RECEIPT_AMOUNT = 10_000000` (putaran 5) dan `MIN_MILESTONE_AMOUNT =
1_000000` (putaran 6, BARU) dilaporkan karena literal memakai underscore.
Underscore di sini disengaja untuk keterbacaan (10 dan 1 tUSD8 dengan
6 desimal) — pola yang sama dipakai di seluruh tes (`M1 = 100_000000`).
Nilai literalnya benar (10.000.000 dan 1.000.000 unit terkecil) dan dites
(`testReceiptAtThresholdRecorded`, `testMilestoneAtMinimumAccepted`).
Tidak ada perubahan kode.

### Catatan putaran 5 — `claimDisputeTimeout` di triage 3–4
Fungsi baru `claimDisputeTimeout` muncul di `reentrancy-benign` dan
`timestamp` dengan pola yang sama seperti `claimExpired`: status milestone
diubah menjadi Released SEBELUM transfer, fungsi memakai `nonReentrant`,
dan perbandingan timestamp (`deadline` + `disputeRaisedAt + 14 days`)
adalah semantik timeout itu sendiri — manipulasi miner dalam hitungan
detik tidak mengubah timeout berdurasi hari. Dites: 5 tes baru
(`testDisputeTimeoutBeforeTimeoutReverts`,
`testDisputeTimeoutBeforeDeadlineReverts`,
`testDisputeTimeoutPaysFreelancer`, `testDisputeTimeoutOnlyFreelancer`,
`testDisputeTimeoutNotDisputedReverts`) + 1 skenario korpus hostile
(`testHostileArbitratorDisappears`).

## Tes invariant (Foundry, `test/AmanBayarInvariant.t.sol`)
Handler acak menjalankan create/accept/release/claim/dispute/resolve/cancel
dan memeriksa empat invariant setiap akhir run:
1. saldo token kontrak >= jumlah `totalLocked` semua escrow (tidak pernah
   kekurangan dana);
2. jumlah `totalPaid` di `workHistory` == total payout yang dikwitansikan
   ke freelancer (putaran 5: hanya milestone >= 10 tUSD8 yang mendapat
   kwitansi — kwitansi tidak pernah melebihi payout yang dikwitansikan);
3. jumlah `completed` di `workHistory` == jumlah milestone yang dibayar
   dan dikwitansikan;
4. dana kekal: terkunci + dibayar + refund + fee == total yang pernah dikunci.
Jalankan: `forge test --match-contract AmanBayarInvariantTest`
(default 256 run, 15.000 call per run — lihat `foundry.toml` bila diubah).

## Yang BELUM dilakukan (jujur)
- Tidak ada audit profesional / audit eksternal.
- Tidak ada bug bounty / review eksternal atas kontrak ini.
- Slither dijalankan putaran 4 (13 temuan) dan diulang putaran 5 (16
  temuan, semua INFO) dan putaran 6 (17 temuan, semua INFO); jalankan ulang setiap kali kontrak berubah:
  `PATH="$HOME/.foundry/bin:$PATH" <venv-slither>/bin/slither
  src/AmanBayar.sol --filter-paths "lib|test"`.
