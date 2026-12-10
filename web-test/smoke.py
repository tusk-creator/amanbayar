"""Smoke test web/index.html AmanBayar dengan Playwright (repo bank venv-web).

Bukan tes MetaMask nyata (tidak ada wallet di sandbox): yang diuji adalah
render halaman, semua tombol/aksi ada, dan kegagalan ditangani dengan pesan
jelas di log (bukan crash / halaman blank). RPC Aevum + CDN ethers mungkin
tidak terjangkau dari sandbox — itu dicatat, bukan disembunyikan.
Jalankan: ~/workspace/emmi/dorahacks/repos-baru/venv-web/bin/python web-test/smoke.py
"""
import pathlib
from playwright.sync_api import sync_playwright

HERE = pathlib.Path(__file__).resolve().parent
PAGE = (HERE.parent / "web" / "index.html").as_uri()
OUT = HERE
RESULTS = []


def check(name, ok, detail=""):
    RESULTS.append((name, ok, detail))
    print(("PASS " if ok else "FAIL ") + name + (f" — {detail}" if detail else ""))


with sync_playwright() as p:
    browser = p.chromium.launch(
        executable_path="/opt/hatch/bin/hatch-chromium-sandbox", headless=True
    )
    page = browser.new_page(viewport={"width": 900, "height": 700})
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.on("console", lambda m: errors.append("console." + m.type + ": " + m.text) if m.type == "error" else None)
    page.goto(PAGE, timeout=20000)
    page.wait_for_timeout(1500)

    check("judul halaman", page.title().startswith("AmanBayar"), page.title())
    h1 = page.inner_text("h1")
    check("h1 judul + tagline di paragraf pertama",
          "AmanBayar" in h1 and "Lihat dulu" in page.inner_text("p"), h1[:60])
    for bid in ["connect", "addnet", "view", "create", "accept", "acceptArb", "approveCancel",
                "release", "claim", "dispute", "resolveFree", "resolveClient", "timeoutDispute", "cancel"]:
        check(f"tombol #{bid} ada", page.locator(f"#{bid}").count() == 1)
    check("input fee arbiter ada", page.locator("#feeBps").count() == 1)
    check("area aksi dinamis ada", page.locator("#dynActions").count() == 1)
    check("panel reputasi Kwitansi Kerja ada",
          page.locator("#repFreelancer").count() == 1 and page.locator("#checkRep").count() == 1
          and page.locator("#repView").count() == 1)
    check("profil freelancer Kwitansi Kerja ada (bagian 8)",
          page.locator("#profileFreelancer").count() == 1 and page.locator("#checkProfile").count() == 1
          and page.locator("#profileView").count() == 1)
    check("bagian 8 menyebut daftar kwitansi + reputasi tipis 20 tUSD8",
          "Profil Freelancer" in page.inner_text("body") and "reputasi tipis" in page.inner_text("body").lower()
          and "20 tUSD8" in page.inner_text("body"))
    check("daftar korpus hostile ada (10 serangan)",
          page.locator("#hostileList li").count() == 10)
    check("bagian 6 menyebut ambang minimum kwitansi 10 tUSD8",
          "10 tUSD8" in page.inner_text("body"))
    check("bagian 3 menyebut milestone minimum 1 tUSD8",
          "Milestone minimum 1 tUSD8" in page.inner_text("body"))
    check("bagian 4 menyebut arbiter harus menerima peran",
          "sebelum arbiter menerima peran" in page.inner_text("body"))
    check("input alamat kontrak default terisi",
          page.locator("#contract").input_value().startswith("0xf23B"))

    log = lambda: page.locator("#log").inner_text()
    page.locator("#connect").click()
    page.wait_for_timeout(800)
    check("tanpa MetaMask: pesan jelas di log",
          "MetaMask tidak ditemukan" in log(), log()[-120:])
    page.locator("#acceptArb").click()
    page.wait_for_timeout(800)
    check("terima arbitrase tanpa MetaMask: gagal dengan pesan jelas (bukan crash)",
          "MetaMask tidak ditemukan" in log(), log()[-160:])
    page.locator("#view").click()
    page.wait_for_timeout(3000)
    check("lihat escrow tanpa RPC: gagal dengan pesan (bukan crash)",
          "Gagal membaca escrow" in log(), log()[-160:])
    check("ethers ter-vendor: tidak ada 'ethers is not defined'",
          "ethers is not defined" not in log(), log()[-160:])
    page.locator("#create").click()
    page.wait_for_timeout(800)
    create_log = log()
    check("buat escrow tanpa alamat: ditolak dengan pesan jelas",
          ("tidak valid" in create_log) or ("Gagal buat escrow" in create_log),
          create_log[-160:])
    page.locator("#repFreelancer").fill("0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC")
    page.locator("#checkRep").click()
    page.wait_for_timeout(3000)
    rep_log = log()
    check("cek reputasi tanpa RPC: gagal dengan pesan (bukan crash)",
          "Gagal membaca reputasi" in rep_log, rep_log[-160:])
    page.locator("#repFreelancer").fill("bukan-alamat")
    page.locator("#checkRep").click()
    page.wait_for_timeout(500)
    check("cek reputasi alamat tidak valid: ditolak dengan pesan jelas",
          "tidak valid" in log(), log()[-160:])
    page.locator("#profileFreelancer").fill("0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC")
    page.locator("#checkProfile").click()
    page.wait_for_timeout(3000)
    prof_log = log()
    check("lihat profil tanpa RPC: gagal dengan pesan (bukan crash)",
          "Gagal membaca profil" in prof_log, prof_log[-160:])
    page.locator("#profileFreelancer").fill("bukan-alamat")
    page.locator("#checkProfile").click()
    page.wait_for_timeout(500)
    check("lihat profil alamat tidak valid: ditolak dengan pesan jelas",
          "tidak valid" in log(), log()[-160:])
    page.screenshot(path=str(OUT / "desktop.png"))

    mob = browser.new_page(viewport={"width": 390, "height": 844})
    mob.goto(PAGE, timeout=20000)
    mob.wait_for_timeout(1200)
    check("tampilan mobile: judul + tagline tetap terbaca",
          "AmanBayar" in mob.inner_text("h1") and "Lihat dulu" in mob.inner_text("p"))
    overflow = mob.evaluate(
        "document.documentElement.scrollWidth <= window.innerWidth + 1")
    check("tampilan mobile: tidak ada overflow horizontal", overflow)
    check("tampilan mobile: bagian 8 Profil Freelancer terbaca",
          "Profil Freelancer" in mob.inner_text("body"))
    mob.screenshot(path=str(OUT / "mobile.png"))
    browser.close()

print("ERRORS (console/pageerror):", errors if errors else "tidak ada")
failed = [r for r in RESULTS if not r[1]]
print(f"SMOKE: {len(RESULTS) - len(failed)}/{len(RESULTS)} lolos")
raise SystemExit(1 if failed else 0)
