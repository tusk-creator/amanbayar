# NASKAH VIDEO DEMO — AmanBayar (Aevum Builder Challenge #1)

Durasi target: **3 menit** (maksimal yang disiapkan untuk video pitch; Demo Day
top 5 adalah presentasi live 3–5 menit terpisah di video call 15 Des — naskah
ini juga bisa dipakai sebagai kerangka presentasi live itu).
Bahasa: **Inggris** (SOP kenegaraan: platform luar negeri pakai Inggris).
Suara: female voiceover, ditaruh langsung di video (bukan subtitle).
Status: **SIAP REKAM begitu deploy testnet asli jalan** — semua angka
"[LIVE: ...]" di bawah adalah placeholder yang WAJIB diisi angka live
testnet asli setelah deploy; jangan rekam dengan angka fork lokal.

## 0:00–0:20 — Masalah (20 detik)
Visual: layar invoice freelance + chat klien yang hilang.
"Freelancers finish the work. Then the client disappears — and the invoice
never gets paid. Today, the only protection is trust. AmanBayar replaces
trust with code."

## 0:20–0:45 — Solusi (25 detik)
Visual: arsitektur sederhana — Client → Escrow contract → Freelancer,
arbiter di samping (tidak pegang dana).
"AmanBayar is a milestone escrow on the Aevum testnet. The client locks
tUSD8 up front. The freelancer can see the locked balance on-chain BEFORE
starting work. Milestones release on acceptance — or automatically after
the deadline, if the client goes silent. A dispute goes to a third-party
arbiter who can never take the money."

## 0:45–1:50 — Demo live (65 detik)
Visual: web app (web/index.html) + MetaMask + Aevum explorer, semua live.
Rekam urutan ini setelah deploy testnet asli:
1. "Here is the escrow on-chain." — tunjukkan alamat kontrak live
   [LIVE: contract address] di explorer + saldo terkunci 150 tUSD8.
2. "Create escrow: 100 tUSD8 for milestone one, 50 for milestone two."
   — kirim transaksi, tunjukkan tx hash [LIVE: createEscrow tx hash].
3. "The client accepts milestone one." — releaseMilestone, tunjukkan
   freelancer menerima 100 tUSD8 [LIVE: release tx hash + saldo freelancer].
4. "The client goes silent. Seven days pass." — tunjukkan deadline lewat,
   freelancer claimExpired milestone dua, 50 tUSD8 cair [LIVE: claim tx hash].
5. "And the contract is empty." — saldo kontrak 0, escrowBalance 0.
Angka yang sudah terverifikasi di fork lokal (BOLEH disebut sebagai bukti
pengujian, BUKAN sebagai angka live): 68/68 forge test lolos (57 unit +
8 hostile + 2 fork + 1 invariant), demo fork 150 tUSD8, gas full-flow
760.379. Kwitansi Kerja: setelah langkah 4, tunjukkan workHistory freelancer
di web (bagian 6): 2 milestone selesai, 150 tUSD8 dibayar, 1 tepat waktu —
[LIVE: workHistory setelah klaim].

## 1:50–2:20 — Kwitansi Kerja (30 detik, segmen baru putaran 4)
Visual: panel web bagian 6 "Reputasi freelancer" + event WorkReceipt di explorer.
"But escrow alone is not new — forty-four escrows entered this challenge.
So AmanBayar does one thing more. Every milestone paid writes a work
receipt on-chain: who was paid, how much, on time or not, disputed or not.
The next client reads that reputation BEFORE locking funds. The escrow is
no longer just a vault — it is a machine that builds the freelancer's
portable reputation. [LIVE: tampilkan workHistory + 1 event WorkReceipt.]"

## 2:20–2:40 — Keamanan (20 detik)
Visual: cuplikan kode guard + hasil tes.
"Two real bugs were found and fixed in review. First: the old contract let
the client be their own arbiter — they could win every dispute against
themselves. Now the contract rejects it on-chain. Second: a cancelled
escrow used to fail with a confusing error. Now it says clearly: escrow
cancelled, funds returned. The arbiter's balance is always zero — they
decide, they never hold."

## 2:40–3:00 — Penutup (20 detik)
Visual: README + repo + alamat kontrak + explorer.
"AmanBayar is open source, MIT licensed, built on Aevum testnet with the
tUSD8 stablecoin. One flow, end to end: lock, work, release — or claim.
No trust required. [LIVE: tampilkan alamat kontrak + link repo + link
explorer.] Thank you."

## Catatan rekam
- Rekam SETELAH deploy testnet asli + uji MetaMask nyata (ceklist di
  aevum/CHECKLIST-SUBMIT.md). Video dengan angka fork lokal TIDAK BOLEH
  diklaim sebagai angka live.
- Tampilkan tx hash + explorer di layar, jangan hanya narasi.
- AI disclosure sudah ada di README; tidak perlu diucapkan di video,
  tapi jangan klaim video dibuat tanpa AI kalau voiceover-nya AI.
- File hasil: simpan sebagai `amanbayar/video-demo.mp4` (atau link
  YouTube Unlisted) dan catat link-nya di CHECKLIST-SUBMIT.md.
