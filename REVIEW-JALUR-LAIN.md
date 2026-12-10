# REVIEW JALUR LAIN — AmanBayar (Aevum Builder Challenge #1)

Tanggal: 6 Des 2026, ~01:06–01:20 WIB.
Perintah Mad (6 Des 01:06 WIB): satukan semua kekuatan (repo gudang, Hermes,
OpenClaude, plus opencode, consensus, arena.ai) buat menyingkirkan posisi 2;
kalau satu jalur mentok pindah ke jalur lain yang sah.
Tugas: review independen kode AmanBayar. REVIEW SAJA — tidak ada kode entry
yang diubah, BLOCKER suspensi GitHub di PREFLIGHT.md TIDAK diubah, tidak ada
submit/daftar.

## 1. Jalur yang dicek — mana yang BISA, mana yang TIDAK

| Jalur | Status | Bukti perintah |
|---|---|---|
| opencode | TIDAK | `which opencode` → tidak ada (exit 1) |
| consensus | TIDAK | `which consensus` → tidak ada (exit 1) |
| arena.ai | TIDAK (langsung) | Bukan alat review siap pakai: arena.ai = platform routing model (butuh akun + API key + Codex CLI); arena4.ai = arena self-hosted (butuh CLI lokal + Postgres + setup); agilerl arena = platform RL training (butuh API key + billing). Tidak ada akun/kunci di VM. |
| Hermes (Gemini) | **BISA — dipakai** | `run_hermes_gemini.sh -z "Jawab persis: OK HERMES" --yolo` → "OK HERMES", exit 0. Kuota Gemini sudah reset (sebelumnya 403 pada 4 Des ~01:15 WIB). |
| OpenClaude (Gemini) | BISA (tidak dipakai) | Wrapper `run_oc_gemini.sh` ada, backend Gemini sama seperti Hermes. Tidak dipakai — satu jalur review independen sudah cukup, dan memakai dua jalur LLM yang sama tidak menambah independensi. |

Jalur yang dipakai: **Hermes via Gemini** (satu-satunya jalur review yang
benar-benar jalan di VM). Review Hermes dijalankan 6 Des ~01:12 WIB terhadap:
`src/AmanBayar.sol`, `test/AmanBayar.t.sol`, `README.md`, `rubrik-aevum.md`,
`web/index.html`, `DEMO-REPORT.md`.

## 2. Temuan Hermes (ringkasan setia — bukan karangan)

### Keamanan kontrak
- **(High, menurut Hermes) ERC-20 tanpa return bool:** kontrak memakai
  `require(IERC20(token).transfer(...))`. Token gaya USDT lama tidak
  mengembalikan bool → call bisa revert walau transfer berhasil. Lihat
  catatan verifikasi §3: untuk tUSD8 ASLI temuan ini teredam.
- **(Medium) Fee-on-transfer:** `totalLocked` dicatat dari `total` input;
  kalau token memotong fee, saldo kontrak < `totalLocked` → payout/refund
  terakhir bisa gagal.
- **(Low) Deadline race:** klien bisa front-run `claimExpired` freelancer
  dengan `raiseDispute` setelah deadline lewat, memaksa arbitrase manual.
- **(Low) Reentrancy guard:** guard storage sederhana benar untuk Shanghai,
  tapi tidak melindungi `raiseDispute` (saat ini aman karena tanpa external
  call; berisiko kalau fungsi itu ditambah logika nanti).

### Bug logika yang lolos dari tes
- **(Kritis) Rug-pull via cancel:** `cancelEscrow` membiarkan klien menarik
  SEMUA dana secara sepihak selama semua milestone masih Locked. Tidak ada
  mekanisme "freelancer menerima escrow". Freelancer bisa kerja berminggu-
  minggu lalu klien membatalkan menit sebelum rilis/deadline pertama.
  Motto "lihat dulu, kerja kemudian" melemah: "lihat" ≠ "dijamin".
- **(Logika) Cancel all-or-nothing:** kalau satu milestone saja sudah dirilis/
  disengketakan, klien TIDAK PERNAH bisa membatalkan sisa milestone — dana
  macet sampai arbiter turun tangan untuk tiap milestone tersisa.
- **(Logika) Arbiter tanpa insentif:** tidak ada fee arbiter → pihak ketiga
  netral tidak punya alasan menyelesaikan sengketa → dana bisa terkunci
  tanpa batas waktu.

### Web frontend
- Token tUSD8 di-hardcode (`0x45656983...`); ganti token = ubah kode.
- UI di-hardcode untuk tepat 2 milestone (tombol "Rilis milestone 0" /
  "Klaim milestone 1"); kontrak mendukung 20.
- Validasi input memakai `Number()` × 86400; hari pecahan bisa membuat
  deadline aneh.
- Tidak ada status "Loading / transaksi pending" di tombol — hanya log di
  bawah; pengguna bisa double-click dan memicu prompt MetaMask ganda.

### Skor rubrik Hermes vs self-review putaran 2

| Kriteria | Bobot | Self R2 | Hermes | Alasan Hermes |
|---|---|---|---|---|
| UX | 15 | 12 | 10 | Bersih tapi hardcode 2 milestone; feedback hanya log. |
| Demo | 10 | 8 | 9 | Suite tes 24/24 + tx hash fork terverifikasi. |
| Dokumentasi | 10 | 9 | 9 | README + disclosure AI sangat lengkap. |
| Inovasi | 20 | 16 | 14 | "Claim Expired" bagus, tapi lubang rug-pull melemahkan value prop. |
| Technical | 15 | 14,25 | 11 | Potongan untuk risiko ERC20 + logika cancel rug-pull. |
| Real-world | 15 | 12 | 12 | Utilitas tinggi, diimbangi tanpa insentif arbiter. |
| Safety | 15 | 14,25 | 12 | Cek netralitas bagus; celah ERC20 + rug-pull. |
| **TOTAL** | **100** | **~85,5** | **77** | **Self-score dinilai INFLATED.** |

## 3. Catatan verifikasi penulis file ini (cek ulang temuan Hermes)

Temuan-temuan di atas adalah hasil review Hermes, TAPI dua hal saya cek ulang
sendiri terhadap bukti eksekusi di disk — dan hasilnya mengubah bobotnya:

1. **ERC20 return-bool (High Hermes) → TEREDAM untuk tUSD8 asli.** Demo fork
   memakai tUSD8 ASLI di fork Aevum (`ForkDemo.t.sol`, tUSD8
   `0x456569838f1d43009A91ebA4263147Afd7233483`): `createEscrow`,
   `releaseMilestone`, dan `claimExpired` semuanya SUKSES dengan tx hash
   tercatat di `DEMO-REPORT.md` (mis. createEscrow
   `0xb07d6da147b36e776fd55359fdcbe9a488ffdd9a09616aa90d816f90a7ad46b2`).
   Kalau tUSD8 tidak mengembalikan bool, semua transfer itu akan revert.
   Jadi tUSD8 mengembalikan bool — temuan ini valid sebagai catatan
   keamanan generik (kontrak tidak SafeERC20-style), BUKAN bug hidup untuk
   deployment tUSD8 ini. Bobotnya turun dari High ke Low untuk entry ini.
2. **UI hardcode 2 milestone → TERKONFIRMASI.** `web/index.html` baris 75–76:
   tombol "Rilis milestone 0 (klien)" dan "Klaim milestone 1 setelah deadline
   (freelancer)" memang hardcode. Kontrak mendukung 20 milestone.
3. **Rug-pull cancel → TERKONFIRMASI dari kode.** `cancelEscrow` di
   `AmanBayar.sol` hanya mensyaratkan semua milestone masih Locked dan
   pemanggil = klien; tidak ada `freelancerAccept` atau persetujuan bersama.
   Ini temuan paling penting dari review ini dan belum ada di self-review
   putaran 1 maupun 2.

Dengan koreksi §3 poin 1, skor Hermes yang lebih jujur untuk entry ini
kira-kira **~79–80/100** (Technical naik ~2 poin dari 11 karena ERC20
teredam untuk tUSD8), tetap di bawah self-review 85,5 — self-score masih
dinilai agak inflated, terutama karena lubang rug-pull belum dinilai.

## 4. Rekomendasi perbaikan konkret (urut dampak, untuk putaran 3)

1. **(Tinggi) Tutup lubang rug-pull — `freelancerAccept`.** Tambah fungsi
   `freelancerAccept(escrowId)`: setelah freelancer menerima escrow,
   `cancelEscrow` tidak bisa lagi sepihak (harus persetujuan bersama atau
   dinonaktifkan). Ini membuat status "Locked" benar-benar berarti bagi
   pekerja, dan menguatkan momen wow "lihat dulu, kerja kemudian".
   Tambah tes: cancel sebelum accept lolos; cancel setelah accept gagal;
   accept oleh bukan-freelancer gagal.
2. **(Tinggi, murah) Safe-transfer generik.** Ganti `require(token.transfer)`
   dengan helper low-level yang menerima `returnData` kosong atau bool true
   (pola SafeERC20 tanpa library). Lindungi entry kalau juri menguji dengan
   token lain; 2 tes baru (token tanpa return bool + token fee-on-transfer
   ditolak/tercatat).
3. **(Sedang) Cancel parsial.** Ubah `cancelEscrow` supaya bisa menarik
   HANYA milestone yang masih Locked (bukan all-or-nothing), dengan refund
   = jumlah Locked yang tersisa. Tes: escrow dengan milestone 0 dirilis,
   cancel mengembalikan sisa milestone 1.
4. **(Sedang) Fee arbiter opsional.** `createEscrow` menerima `arbitratorFee`
   (mis. % kecil dari milestone yang disengketakan) yang dibayar saat
   `resolveDispute`. Tanpa ini arbiter tidak berinsentif menyelesaikan.
5. **(Rendah) UI milestone dinamis.** Render baris milestone dari
   `milestoneCount` on-chain (sudah ada di kode, baris 135 index.html),
   bukan 2 tombol hardcode; tambah status "transaksi pending" di tombol.
6. **(Rendah) Deadline race.** Pertimbangkan: setelah deadline lewat,
   `raiseDispute` tetap boleh tapi `claimExpired` tidak bisa lagi diblokir
   oleh sengketa yang dibuka SETELAH deadline (atau: sengketa pasca-deadline
   tetap bisa, tapi arbiter default-nya freelancer kecuali bukti kuat).
   Keputusan desain — catat alasannya di README.

## 5. Yang TIDAK dilakukan

- Tidak ada kode entry yang diubah (review saja, sesuai tugas).
- BLOCKER suspensi GitHub di PREFLIGHT.md tidak diubah; tidak ada submit/
  daftar; tidak ada instalasi opencode/consensus/arena.ai (tidak ada di VM,
  butuh akun/kunci/setup — di luar tugas ini; kalau Mad mau, itu keputusan
  terpisah).
- OpenClaude tidak dipakai: backend-nya Gemini yang sama dengan Hermes,
  jadi bukan jalur independen tambahan.
