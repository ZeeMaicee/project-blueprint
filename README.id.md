# Project Blueprint

[![CI](https://github.com/ZeeMaicee/project-blueprint/actions/workflows/ci.yml/badge.svg)](https://github.com/ZeeMaicee/project-blueprint/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[Website](https://zeemaicee.github.io/project-blueprint/id/) | [English](README.md) | Bahasa Indonesia

**Tautan cepat:** [Mulai cepat](QUICKSTART.id.md) · [Glosarium](references/glossary.md) · [Install](#install) · [Pemakaian](#pemakaian) · [Troubleshooting](#troubleshooting) · [Dukung](#dukung-proyek-ini)

Agent Skill portabel yang mengubah ide proyek — atau desain, arsitektur, maupun codebase yang sudah ada — menjadi rencana lengkap, aman, dan bisa dieksekusi berurutan — **sebelum** kode ditulis.

Skill ini menghasilkan suite dokumentasi lengkap, `AGENTS.md` untuk agent AI, kontrak scope, checklist kesiapan eksekusi, project memory yang terhubung bukti, checklist kualitas requirement milik reviewer, dan rencana eksekusi bertahap dengan security gate wajib. Dokumen juga diperiksa untuk ambiguitas, konsistensi antar-dokumen, dan kesesuaian dokumen dengan kode (convergence). Skill ini bekerja untuk proyek greenfield maupun brownfield: kalau desain layar, brand guideline, dokumen arsitektur, atau repo sudah ada, semuanya dicatat sebagai source of truth lalu dilanjutkan — bukan didesain ulang atau dibangun ulang. Bisa dipakai di OpenCode, Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, Antigravity, dan harness lain yang mendukung format `SKILL.md`.

## Mulai di sini

1. **Pasang** skill dan slash command opsional — lihat [Install](#install).
2. **Jalankan** `/project-blueprint <permintaanmu>` atau prompt bahasa natural — lihat [Pemakaian](#pemakaian).
3. **Ikuti checkpoint-nya**: jawab discovery, setujui satu tahap dalam satu waktu, konfirmasi kesiapan eksekusi, lalu bangun satu fase dalam satu waktu.

[QUICKSTART.id.md](QUICKSTART.id.md) memandu instalasi, eksekusi pertama, empat tahap sign-off, dan troubleshooting dalam sekitar lima menit. Cek instalasi dengan `bash scripts/doctor.sh`, atau cek proyek hasil generate dengan `bash scripts/doctor.sh <project-dir>`; baris terakhirnya harus `Result: OK`.

## Yang dilakukan

| Fase | Output |
|---|---|
| 0. Discovery | Mode proyek (Full, Lean, atau Custom subset), project brief, tech stack terkonfirmasi, constraint, compliance, intake aset yang sudah ada (desain, dokumen, kode) |
| 1. Scaffold | Kerangka `docs/`, 3 checklist, `docs/design/`, `AGENTS.md`, `.env.example`, `.gitignore` |
| 2. Documents | Empat tahap berurutan: business scope (Stage 1), requirements & architecture (Stage 2), quality & delivery (Stage 3), execution pack (Stage 4). Tiap tahap diisi, diklarifikasi, dicek, dan di-sign-off sebelum lanjut; 14 dokumen proyek + 21 dokumen vibe coding agent pack dengan disiplin marker (`[Fill]`, `[NEEDS CLARIFICATION]`, `[ASSUMPTION]`); scope boundaries (`00-index.md` §1.1) dan project memory awal |
| 2.5. Clarify & consistency check | Clarify per tahap (maks 5 pertanyaan terarah), `validate-docs.sh --stage <N>` dan `review-digest.sh --stage <N>` ter-scope, consistency check penuh sebelum sign-off Stage 4, checklist requirement milik reviewer |
| 3. Phase plan | File fase bernomor dengan task yang bisa dilacak (`T-001 [P] [FR-xx] [path]`), urutan tests-first, checkpoint, slice MVP-first; Definition of Ready, checklist pre-execution (`G1-14`), `preflight.sh` |
| 4. Execution | Satu fase dalam satu waktu; scope guard dengan change request `CR-xx`; baca/tulis handoff memory per sesi; converge check menambahkan gap sebagai task `CT-xx` sebelum fase dinyatakan Done |
| 5. Pre-deploy gate | Reduce attack surface, harden access, visibility & recovery, verdict converge akhir, audit memory (`VR-12`), checklist web launch untuk proyek ber-UI web (`WR-01`) |
| 6. Post-deploy gate | Restore drill (0 error), monitoring, runbook & DRP terverifikasi, cek ulang web live (`PD-09`), hasil deploy dicatat di memory |

## Pilih jalurmu

| Tujuanmu | Mulai dengan | Yang terjadi |
|---|---|---|
| Mulai dari ide | `/project-blueprint Mulai proyek baru: …` | Discovery Full atau Lean, lalu dokumen bertahap |
| Melanjutkan repo yang sudah ada | `/project-blueprint Dokumentasikan dan kembangkan repo ini: …` (jalankan dari root repo) | File yang ada dilewati dan tidak pernah ditimpa; kode, skema, API, dan test saat ini menjadi baseline as-is |
| Memakai desain atau brand yang sudah ada | Sertakan link Figma, screenshot, atau brand guide di pesanmu | Desain yang ada menjadi sumber kebenaran visual di `09-uiux-spec.md` dan tidak didesain ulang |
| Melanjutkan pekerjaan sebelumnya | `/project-blueprint Lanjutkan blueprint ini` | Membaca `docs/00-index.md`, checklist, dan project memory, lalu menyebut langkah berikutnya |
| Hanya membuat dokumen tertentu | `/project-blueprint Buatkan PRD, ERD, dan arsitektur untuk ide ini` | Menjalankan discovery, lalu mengisi dokumen yang diminta di dalam alur bertahap |
| Merencanakan atau mengeksekusi fase | `/project-blueprint Pecah pekerjaan jadi fase dan siapkan fase 1` | Mengecek sign-off tahap, menyusun rencana fase, menyiapkan kesiapan, dan menunggu `G1-14` |
| Memeriksa kesiapan deploy | `/project-blueprint Verifikasi kesiapan deploy proyek ini` | Menjalankan consistency review, cek Gate 2, dan (untuk UI web) checklist web launch |

## Kapan jangan pakai

Project Blueprint sengaja dibuat menyeluruh: ini alur dokumentasi dan verifikasi, bukan generator kode. Lewati skill ini, atau pakai Lean mode saja, kalau:

- Kamu cuma butuh script sekali pakai, prototipe sekali buang, atau spike yang nanti dihapus — sign-off bertahap dan file fase lebih mahal daripada kodenya.
- Pekerjaannya perbaikan kecil (typo, bump dependency, perbaikan satu baris) di repo yang sudah ada — pakai alur issue dan pull request repo itu.
- Tidak akan ada yang menulis atau merawat kodenya — scaffold dan gate baru berguna kalau implementasi berlanjut.
- Organisasimu sudah mewajibkan proses dan template yang bertabrakan dengan ini — pertahankan prosesmu dan ambil hanya checklist atau konvensi yang cocok.
- Kamu butuh sertifikasi hukum, penetration test, SLA uptime, atau proteksi runtime — skill ini menyusun requirement dan security gate, tetapi bukan audit, review hukum, atau layanan hosting.
- Kamu butuh pipeline otonom tanpa manusia yang bisa memberi sign-off — empat persetujuan tahap dan konfirmasi `G1-14` wajib dan tidak pernah disetujui otomatis.

## Mode proyek

Discovery Round 0 menanyakan dua pertanyaan sekaligus: Q0.1 `How much documentation should this project get?` dengan tiga pilihan, dan Q0.2 bahasa output (`Bahasa Indonesia` atau `English`, tanpa default). Tiap mode juga bisa dipilih langsung: tulis "mode lean" di prompt untuk melewati pertanyaan mode, atau pakai `--mode lean` di scaffold.

| Mode | Yang didapat | Discovery | Security gate & verifikasi user |
|---|---|---|---|
| **Full blueprint** (Recommended, default) | 14 dokumen proyek + index, agent pack 21 dokumen + index, 3 checklist | Semua round (1A–5D + 6) | Wajib |
| **Lean mode** | Dokumen inti + index: `00-index`, `01-brd`, `02-prd`, `03-srs`, `04-sad`, `07-ddd`, `08-api-spec`*, `09-uiux-spec`*, `11-test-plan`, `12-deployment-plan`, `13-operations-runbook`, `14-drp`; agent pack inti (`README`, `00-project-rules`, `03-orchestrator`, `04-planner-agent`, `12-reporter-agent`, `14-project-memory`, `15-workflow`, `20-roadmap`). Dokumen yang dilewati (`05-hld`, `06-lld`, `10-tdd`) ditandai `N/A` di `00-index.md`. | Round inti saja; Round 4 dan 5A–5B dilewati dan dicatat dengan default: tanpa skill opsional, solo, monorepo, dev + production, simple recreate | Wajib |
| **Custom subset** | Mulai dari Full dan pilih `Custom subset`. Hanya 05, 06, 10, 08 (tanpa API) dan 09 (tanpa UI) yang boleh `N/A` | Sesuai kebutuhan | Wajib di semua mode. Tanpa bukti inti, hasil tetap draf |

\* Dalam Lean atau Custom, tandai 08 sebagai `N/A` bila tidak ada API dan 09 bila tidak ada UI. Perbarui §2.3, §2.6 dan §3 bersamaan. Full tetap menyertakan keduanya dengan keterangan bila tidak berlaku. Untuk proyek yang jelas kecil atau solo, Round 0 memindahkan `Lean mode` ke urutan pertama dan menandainya `(Recommended)` supaya dokumen yang dihasilkan realistis dibaca habis; selain itu `Full blueprint` tetap direkomendasikan. Lean mode bersifat deterministik: `scripts/scaffold.sh <dir> "<Nama>" --mode lean` menghasilkan set lean, dan `validate-docs.sh` membaca `Project mode` dari `00-index.md` sehingga hanya mewajibkan dokumen yang dihasilkan mode tersebut. Upgrade dari Lean ke Full nanti berupa change request `CR-xx` yang menambahkan dokumen yang dilewati.

## Bahasa

Round 0 menanyakan Q0.2 bersamaan dengan mode proyek: pertanyaan berikutnya, dokumen yang dihasilkan, laporan, dan ringkasan fase mau memakai `Bahasa Indonesia` atau `English`? Jawabannya dicatat sebagai `Output language` di Project brief (`docs/00-index.md`). Tidak ada opsi rekomendasi, jadi `default` tidak pernah menjawabnya dan bahasa tidak pernah ditebak; kalau pesan pertama sudah menyebut bahasa, jawaban itu dikonfirmasi di ringkasan. Pertanyaan sebelum Q0.2 memakai bahasa pesan pertama.

Setelah Q0.2, isi dokumen, pertanyaan, deskripsi opsi, laporan, dan ringkasan fase memakai bahasa output pilihan itu. Heading template, header tabel, label field kanonik (`Project mode`, `Output language`), nilai status, marker, ID, kode dokumen, nama file, dan output script deterministik tetap canonical English supaya agent, script, dan tool bisa mem-parsing-nya secara konsisten.

## Desain, dokumen, dan kode yang sudah ada

Skill ini tidak terbatas untuk proyek greenfield. Discovery Round 1C menanyakan secara eksplisit apa yang sudah ada — desain layar atau aset brand, dokumen arsitektur atau produk, dan repo yang sudah berjalan — tanpa opsi rekomendasi default, jadi tidak ada yang ditebak. Kalau aset ada, skill meminta link, export, atau path-nya lalu mencatatnya di `docs/00-index.md` (`Design source`, `Existing docs & code`).

- **Desain atau brand yang sudah ada** — mockup, Figma, design token, atau brand guideline menjadi sumber kebenaran visual di `docs/09-uiux-spec.md` §9: token, tipografi, komponen, dan aset brand-nya diekstrak ke §10–§14, bukan dikarang ulang. Skill tidak mendesain ulang atau mengganti style-nya; masalah kontras dan aksesibilitas dicatat sebagai temuan. `ui-ux-pro-max` dilewati secara default supaya tidak menggantikan desain yang sudah ada.
- **Arsitektur atau dokumen produk yang sudah ada** — kondisi saat ini dicatat sebagai baseline as-is (`docs/04-sad.md` §1.1), skema dan kontrak API yang ada mengisi `07-ddd.md` dan `08-api-spec.md`, dan bagian baru atau yang berubah ditandai to-be.
- **Repo yang sudah ada** — jalankan scaffold dari root repo: file yang sudah ada dilewati dan tidak pernah ditimpa (`FORCE=1` hanya dengan persetujuan eksplisit). Hasil baseline test/build dicatat di `docs/11-test-plan.md` §1.1, path yang ada masuk kontrak scope, dan fase-fase melanjutkan yang sudah berjalan alih-alih membangun ulang. Scan deterministik hanya mencakup Markdown milik blueprint, jadi file milik repo (`CHANGELOG.md`, `vendor/`, `README.md`/`AGENTS.md` root tanpa sentinel) tidak memicu false positive; pakai `.blueprintignore` atau `--exclude` untuk Markdown lama di `docs/`, dan `--include` untuk memindai file tambahan secara eksplisit.
- **File lokal** — referensi desain yang dibagikan bisa disimpan di `docs/design/` dengan izin user; jangan pernah commit secret, data pelanggan, atau PII.

Aset yang sudah ada bersifat read-only kecuali kontrak scope mengizinkan perubahan, dan tidak ada desain atau kode yang ada yang ditulis ulang dari nol tanpa persetujuan eksplisit user.

## Dokumen yang dihasilkan

| # | Dokumen | File |
|---|---|---|
| 0 | Project Index & Trackers | `00-index.md` |
| 1 | Business Requirement Document | `01-brd.md` |
| 2 | Product Requirement Document | `02-prd.md` |
| 3 | Software Requirement Specification | `03-srs.md` |
| 4 | Software Architecture Document (dengan baseline as-is) | `04-sad.md` |
| 5 | High-Level Design | `05-hld.md` |
| 6 | Low-Level Design | `06-lld.md` |
| 7 | Database Design Document (dengan ERD) | `07-ddd.md` |
| 8 | API Specification | `08-api-spec.md` |
| 9 | UI/UX Specification (dengan sumber desain yang ada) | `09-uiux-spec.md` |
| 10 | Technical Design Document | `10-tdd.md` |
| 11 | Test Plan (dengan baseline test yang ada) | `11-test-plan.md` |
| 12 | Deployment Plan | `12-deployment-plan.md` |
| 13 | Operations Runbook | `13-operations-runbook.md` |
| 14 | Disaster Recovery Plan | `14-drp.md` |

Scaffold juga membuat checklist kualitas requirement milik reviewer di `docs/checklists/requirements.md`, checklist kesiapan eksekusi milik agent (dikonfirmasi user) di `docs/checklists/pre-execution.md`, dan checklist web launch di `docs/checklists/web-launch.md` (untuk proyek dengan UI web; tandai `N/A` bila tidak relevan).

## Vibe coding pack

Dihasilkan ke `docs/agents/` bersama dokumen proyek. Pack ini menjaga vibe coding multi-agent tetap terarah: setiap agent punya peran, kontrak handoff, dan bukti yang wajib disiapkan.

| # | Dokumen | File |
|---|---|---|
| 0 | Indeks pack | `agents/README.md` |
| 1 | Aturan proyek | `agents/00-project-rules.md` |
| 2 | Ikhtisar sistem | `agents/01-system-overview.md` |
| 3 | Indeks arsitektur | `agents/02-architecture.md` |
| 4 | Orchestrator | `agents/03-orchestrator.md` |
| 5 | Planner agent | `agents/04-planner-agent.md` |
| 6 | Architect agent | `agents/05-architect-agent.md` |
| 7 | Backend agent | `agents/06-backend-agent.md` |
| 8 | Frontend agent | `agents/07-frontend-agent.md` |
| 9 | QA agent | `agents/08-qa-agent.md` |
| 10 | Debug agent | `agents/09-debug-agent.md` |
| 11 | Security agent | `agents/10-security-agent.md` |
| 12 | DevOps agent | `agents/11-devops-agent.md` |
| 13 | Reporter agent | `agents/12-reporter-agent.md` |
| 14 | Komunikasi agent | `agents/13-agent-communication.md` |
| 15 | Project memory (ADR, pelajaran, constraint, handoff sesi, arsip) | `agents/14-project-memory.md` |
| 16 | Workflow | `agents/15-workflow.md` |
| 17 | Struktur repositori | `agents/16-repository-structure.md` |
| 18 | Coding standard | `agents/17-coding-standard.md` |
| 19 | Testing standard | `agents/18-testing-standard.md` |
| 20 | Indeks deployment | `agents/19-deployment.md` |
| 21 | Roadmap | `agents/20-roadmap.md` |

`agents/02-architecture.md` dan `agents/19-deployment.md` hanya indeks yang menunjuk ke `04-sad.md`/`05-hld.md` dan `12-deployment-plan.md`, jadi isinya tidak diduplikasi.

## Alur kualitas

Pemeriksaan ini berjalan sebelum tiap sign-off tahap, sebelum kode ditulis, dan sebelum sebuah fase dinyatakan selesai:

- **Scope guard** — `references/scope-guard.md` mendefinisikan scope skill sendiri, kontrak scope untuk agent di `docs/00-index.md` §1.1 (path yang boleh diubah, area read-only, aksi terlarang, dependency yang disetujui), sinyal scope creep, dan protokol change request `CR-xx`.
- **Disiplin marker** — `[Fill: ...]` adalah placeholder yang harus diganti, `[NEEDS CLARIFICATION: <question>]` menandai hal kritikal yang tidak boleh ditebak AI, `[ASSUMPTION: <statement>]` menandai default non-kritikal. Hanya pengecualian nonwajib dengan penanggung jawab dan tanggal kedaluwarsa yang boleh ditulis sebagai `[WAIVED: ...]` dan dicatat di `docs/00-index.md` §2.4. Setiap `[ASSUMPTION]` dan keputusan kunci dicantumkan di §2.4 **Decisions to confirm** dan diparaf user; asumsi tanpa paraf memblokir sign-off.
- **Efficient code** — hard rule 17 mencegah kode hasil generate terlihat generik atau membengkak: agent wajib memakai ulang kode yang ada dan standard library lebih dulu, membuat diff terkecil yang terbaca di file yang ada, serta menghindari abstraksi spekulatif, wrapper, dead code, komentar naratif, dan ribuan baris padahal beberapa baris jelas cukup. Size trigger (~150+ baris bersih baru, file baru > ~200 baris, fungsi > ~50 baris) memaksa review penyederhanaan atau justifikasi tercatat, dan converge check serta QA menandai duplikasi dan dead code. Ringkas tidak pernah mengorbankan validasi, error handling, typing, aksesibilitas, keamanan, atau test. Lihat `AGENTS.md` → Code efficiency dan `docs/agents/17-coding-standard.md` §3.1.
- **Review digest** — `scripts/review-digest.sh <project-dir> [--stage <1-4>]` mencetak semua `[ASSUMPTION]`, `[NEEDS CLARIFICATION]`, dan placeholder tersisa pada tahap berjalan supaya tidak ada yang ditebak diam-diam sebelum sign-off. Pakai `--include` untuk file atau direktori tambahan, `--exclude` untuk pola glob, dan `.blueprintignore` untuk pengecualian permanen.
- **Cakupan scan** — scan deterministik hanya mencakup Markdown milik blueprint: `docs/` (tanpa `docs/design/*` dan direktori vendor/build) plus `README.md` dan `AGENTS.md` root selama membawa `<!-- project-blueprint:scaffold -->`. Markdown milik repo seperti `CHANGELOG.md`, `vendor/`, dan file root lama tidak dipindai; tambahkan `.blueprintignore` atau `--exclude` untuk file lama di `docs/`, atau `--include` untuk memindai file ekstra secara sengaja.
- **Clarify** — berjalan pada dokumen tiap tahap dalam 10 kategori ambiguitas dan menanyakan maksimal 5 pertanyaan berdampak tinggi dengan opsi pilihan (dalam batch maksimal 3 pertanyaan), lalu menulis jawabannya kembali ke dokumen.
- **Consistency check** — `scripts/validate-docs.sh <project-dir> [--stage <1-4>]` memeriksa secara deterministik file wajib, placeholder tersisa, code fence, jangkar Mermaid/hard-rule wajib, kontrak scope, aset verifikasi (§2.4 Decisions to confirm, §2.6 coverage map), token status yang persis kanonik di `docs/00-index.md` §2.6, §4, dan §5, catatan kesiapan eksekusi, checklist, handoff memory, link Markdown relatif, dan kebersihan `.env`. `--stage` membatasi scan Markdown ke dokumen blueprint kumulatif sampai tahap sign-off tersebut. Pass manual read-only memeriksa duplikasi, ambiguitas, underspecification, keselarasan hard rule, coverage gap, dan inkonsistensi, dengan laporan severity (CRITICAL → LOW).
- **Preflight** — `scripts/preflight.sh` memeriksa kesiapan eksekusi secara deterministik sebelum baris kode pertama: validator bersih, kontrak scope ada, checklist lengkap dan ditandatangani, fase aktif punya task/AC/SC yang bisa dilacak, handoff memory ada. Setelah fase terakhir Done, `--closeout` memeriksa semua baris dan file fase berstatus Done lengkap dengan tanggal dan bukti, semua task/AC/SC tercentang, handoff terbaru mencakup fase terakhir, dan bukti web-launch lokal tercatat; Gate 2 dan Gate 3 tetap menjadi gate deploy terpisah. Script ini tidak pernah menggantikan konfirmasi user.
- **Upgrade template** — `scripts/upgrade.sh <project-dir> [--dry-run]` memperbarui proyek yang dihasilkan scaffold versi lama. `VERSION` menjadi satu-satunya sumber versi skill; `scaffold.sh` menambahkan `<!-- project-blueprint: vX.Y.Z -->` di akhir setiap file Markdown hasil render dan menulis `.project-blueprint.json` yang mencatat versi scaffold serta SHA-256 setiap file template yang belum tersentuh (tanpa baris marker versi). File yang masih cocok dengan hash manifest diperbarui di tempat, marker versi disegarkan tanpa mengubah isi milikmu, dan file yang sudah kamu edit tidak pernah ditimpa — template baru ditulis di sebelahnya sebagai `<file>.blueprint-new` untuk digabung manual. Proyek tanpa manifest (scaffold lama) dianggap sudah dikustomisasi. `--dry-run` menampilkan rencana dan diff tanpa menulis apa pun; file yang hilang hanya dilaporkan, tidak dibuat ulang.
- **Laporan traceability** — `scripts/trace-report.sh <project-dir> [--strict]` mencetak matriks requirement → task fase → acceptance/security criterion → test case → bukti. Error: FR tanpa task fase, tag task yang menunjuk ID tak terdefinisi, AC/SC tanpa task atau baris bukti, test case yang merujuk requirement tak dikenal, dan baris bukti selesai yang menyebut path file yang tidak ada. Warning — FR yang hanya muncul di satu dokumen, NFR tanpa task atau test case, BR yang tidak terhubung ke FR — baru menggagalkan dengan `--strict`; baris NFR yang ditandai `N/A` (misalnya NFR kualitas web di proyek non-web) dilaporkan sebagai `N/A`, bukan gap.
- **Converge** — sebelum fase dinyatakan Done (dan sekali lagi sebelum Gate 2), membandingkan kode, test, dan dokumen dengan intent fase lalu menambahkan gap sebagai task `CT-xx`. Task lama tidak pernah ditulis ulang.
- **Project memory** — `references/memory-protocol.md` mengatur cara agent membaca memory di awal sesi, menulis keputusan/pelajaran/handoff, menjaga entri terhubung bukti, memadatkan/mengarsipkan entri lama, dan mengaudit memory sebelum Gate 2 (`VR-12`).

Jalankan pemeriksaan penuh sebelum persetujuan Stage 4, sebelum coding, dan sebelum Gate 2. Ulangi setelah perubahan. Hanya Markdown tambahan yang boleh dikecualikan. Pertahankan heading, nama kolom, label, ID, dan status standar saat menerjemahkan isi. Round 4 selalu memerlukan persetujuan eksplisit terpisah untuk tiap integrasi. Jawaban `default` tidak memberi izin. Di Lean, catat `No — lean mode` untuk keduanya.

Gunakan `SKILL_DIR` dan `PROJECT_DIR` dari output scaffold. Sesuaikan nama fase dengan file sebenarnya.

```sh
# Cek deterministik dokumen pada proyek hasil generate
bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR"

# Cek ter-scope sebelum sign-off Stage 1
bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage 1
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage 1

# Cetak semua [ASSUMPTION], klarifikasi terbuka, dan placeholder tersisa
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR"

# Pindai file tambahan atau lewati Markdown lama di docs/
bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --include notes/legacy.md --exclude "docs/legacy/*"

# Cek kesiapan eksekusi sebelum Phase 4
PHASE=phase-01-setup.md
bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare
# Setelah PREPARED, catat konfirmasi G1-14, §2.5, §2.6 dan Gate 1 beserta bukti G1-12.
bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"

# Cek closeout setelah semua fase Done (Gate 2 dan Gate 3 tetap terpisah)
bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout

# Perbarui proyek dari scaffold versi lama (file yang kamu edit tidak pernah ditimpa)
bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR" --dry-run
bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR"

# Traceability requirement → task → test → bukti
bash "$SKILL_DIR/scripts/trace-report.sh" "$PROJECT_DIR" --strict
```

Proyek baru sebaiknya berupa repositori Git sebelum diedit (`git init && git add -A && git commit -m "chore: scaffold"`). Tanpa Git, `validate-docs.sh` memberi peringatan bahwa file `.env`-style yang di-track tidak bisa diperiksa.

Lihat [`references/clarify.md`](references/clarify.md), [`references/consistency-check.md`](references/consistency-check.md), [`references/scope-guard.md`](references/scope-guard.md), [`references/memory-protocol.md`](references/memory-protocol.md), [`references/converge.md`](references/converge.md), [`references/checklists/requirements.md`](references/checklists/requirements.md), [`references/checklists/pre-execution.md`](references/checklists/pre-execution.md), dan [`references/checklists/web-launch.md`](references/checklists/web-launch.md).

## Contoh proyek

[`examples/link-checker`](examples/link-checker) adalah proyek Lean mode lengkap untuk CLI Python 3.11 fiktif tetapi realistis yang memeriksa link Markdown. Contoh ini mencakup sign-off semua tahap, dokumen API/UI dan NFR web yang `N/A`, task yang bisa dilacak, file bukti yang selesai, project memory, dan closeout, sementara Gate 2 dan Gate 3 tetap `Not started`. [`examples/README.md`](examples/README.md) mencantumkan urutan baca dan cara memverifikasinya:

```sh
bash scripts/validate-docs.sh examples/link-checker
bash scripts/preflight.sh examples/link-checker --closeout
bash scripts/trace-report.sh examples/link-checker --strict
bash scripts/upgrade.sh examples/link-checker --dry-run
```

## Verifikasi user sebelum coding

Proyek hasil generate memverifikasi dokumen dalam **empat tahap berurutan** yang dicatat di `docs/00-index.md` §2.1–§2.3 (juga disalin di `README.md`, `AGENTS.md`, dan banner di tiap dokumen kunci). AI mengisi dan menyajikan satu tahap dalam satu waktu — tidak pernah 14 dokumen sekaligus — lalu menunggu persetujuan eksplisit user sebelum mengisi dokumen tahap berikutnya. Checklist milik reviewer `docs/checklists/requirements.md` direview di Stage 4.

| Tahap | Dokumen yang diverifikasi user | Membuka |
|---|---|---|
| Stage 1 — Business scope | `00-index.md` (project brief + scope contract §1.1), `01-brd.md`, `02-prd.md` | Pengisian dokumen turunan (Stage 2) |
| Stage 2 — Requirements & architecture | `03-srs.md`, `04-sad.md`, `05-hld.md`, `06-lld.md`, `07-ddd.md`, `08-api-spec.md`, `09-uiux-spec.md` (kalau ada UI) | Pengisian dokumen delivery (Stage 3) |
| Stage 3 — Quality & delivery | `10-tdd.md`, `11-test-plan.md`, `12-deployment-plan.md`, `13-operations-runbook.md`, `14-drp.md` | Pembuatan phase plan dan execution pack (Stage 4) |
| Stage 4 — Execution pack | `00-project-rules.md`, `15-workflow.md`, `20-roadmap.md`, `AGENTS.md`, phase plan (`docs/phases/phase-*.md`), dan `docs/checklists/requirements.md` | Coding (Phase 4), setelah kesiapan eksekusi |

Sebelum tiap sign-off tahap, clarify menyelesaikan marker kritikal, validator ter-scope lolos (`validate-docs.sh <project-dir> --stage <N>`), dan digest direview (`review-digest.sh <project-dir> --stage <N>`). Sebelum persetujuan Stage 4, consistency check penuh harus nol temuan CRITICAL/HIGH terbuka. Persetujuan dicatat di `docs/00-index.md` §2.3 dalam tabel **Stage approvals** dan **Document sign-off**; waiver dan klarifikasi terselesaikan dicatat di §2.4, bersama **Decisions to confirm** — user memaraf setiap `[ASSUMPTION]` dan keputusan kunci di sana. Kalau user minta perubahan, dokumen tahap itu diperbarui, dicek ulang, dikonfirmasi ulang, dan coverage map di-refresh.

Sebelum tahap terkait (konfirmasi ulang kalau berubah setelah tahapnya):

| Kapan | Dokumen yang harus diverifikasi user |
|---|---|
| Sebelum fase implementasi | `05-hld.md`, `06-lld.md` |
| Sebelum fase UI | `09-uiux-spec.md` (termasuk sumber desain yang sudah ada di §9) |
| Sebelum coding teknis | `10-tdd.md` |
| Sebelum QA | `11-test-plan.md` |
| Sebelum deploy (Gate 2) | `12-deployment-plan.md`, `13-operations-runbook.md`, dan, untuk proyek dengan UI web, `docs/checklists/web-launch.md` (`WR-01`) |

Verification coverage map di `docs/00-index.md` §2.6 mencantumkan semua file yang dihasilkan, siapa yang memverifikasi (`User`, `Agent`, `Validator`, atau `N/A — lean mode`), dan kapan. File milik agent dicek oleh AI, `validate-docs.sh`, `preflight.sh`, dan consistency check; tidak di-sign-off user kecuali tertulis di map. Sebelum coding, map tidak boleh punya baris `Pending` yang belum dijelaskan.

Gate 1 memeriksa sign-off bertahap (`G1-11`), consistency check (`G1-12`), checklist requirement (`G1-13`), kesiapan eksekusi (`G1-14`, dicatat di §2.5 setelah checklist pre-execution lengkap dan dikonfirmasi), dan requirement web launch (`G1-15`, atau `N/A — no web UI`). Gate 2 memeriksa sign-off deployment (`VR-10`), verdict converge (`VR-11`), audit memory (`VR-12`), dan untuk proyek ber-UI web checklist web launch (`WR-01`).

## Scope guard dan project memory

- **Scope guard** (`references/scope-guard.md`): kontrak untuk agent di `docs/00-index.md` §1.1 memuat in/out scope, non-goal, path yang boleh diubah, area read-only, aksi terlarang, dependency yang disetujui, dan batas data. Pekerjaan di luar scope menghentikan fase dan menjadi change request `CR-xx` yang butuh persetujuan user sebelum dokumen, file fase, dan memory diperbarui.
- **Kesiapan eksekusi** (`references/checklists/pre-execution.md`): 28 item milik agent yang dikonfirmasi user, mencakup scope, dokumen/gate, kesiapan fase, environment/secret, serta bukti/kondisi berhenti — checklist yang menjadi syarat `G1-14`.
- **Kesiapan web launch** (`references/checklists/web-launch.md`): 20 item berbasis bukti (`WL-01`–`WL-20`) mencakup UX di HP asli, tujuan halaman/CTA spesifik, penempatan kontak, tautan berfungsi, halaman 404 membantu, kontras, social proof asli, formulir dan pesan konfirmasi, halaman kebijakan privasi, judul/meta description/Open Graph/favicon/alt text, `robots.txt`/noindex, submit sitemap, event analytics, serta uji lintas perangkat/browser — gate kondisional di balik `WR-01` (Gate 2) dan `PD-09` (Gate 3).
- **Project memory** (`references/memory-protocol.md`): `docs/agents/14-project-memory.md` berlapis: invariant, ADR, pelajaran, glossary, constraint/asumsi dengan kedaluwarsa, pertanyaan/risiko terbuka, known issues, handoff sesi, catatan environment, arsip, dan health check. Append-only, terhubung bukti, tanpa secret atau PII.

## Keamanan bawaan

- **Backup 3-2-1-1-0**: 3 salinan, 2 jenis media, 1 offsite, 1 immutable/offline, **0 error saat restore**
- Akses production dan backup dipisah (kredensial, role, akun berbeda)
- MFA/2FA wajib untuk akun privilese, cloud, repo, dan backup
- Service account dipisah dari user account, least privilege, bisa dirotasi
- `.env` tidak pernah di-commit; secret manager + `.env.example` + secret scanning di CI
- Database dinormalisasi ke 3NF/BCNF dengan pengecualian terdokumentasi
- Gate pra-deploy: **reduce attack surface**, **harden access**, **visibility & recovery**

## Integrasi skill opsional

Saat discovery (Round 4, setelah tech stack dan sebelum delivery), skill menanyakan lewat pilihan interaktif apakah mau install dan memakai dua skill pihak ketiga:

| Skill | Repositori | Dipakai untuk |
|---|---|---|
| UI/UX Pro Max | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Design system dan spesifikasi UI/UX (`09-uiux-spec.md`), fase UI |
| Security Audit | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) | Draft threat model, diff review, bukti audit pra-deploy (Gate 2) |

Untuk masing-masing, pilih **Ya, install & pakai (Recommended)**, **Ya, sudah terpasang**, atau **Tidak, lewati**. Kalau desain layar atau design system/brand sudah ada, opsi `Tidak, lewati` jadi rekomendasi untuk UI/UX Pro Max supaya tidak menggantikan desain visual yang sudah ada. Tidak ada yang di-install tanpa persetujuan eksplisit. Detail dan perintah install ada di [`references/integrations.md`](references/integrations.md).

## Pertanyaan interaktif yang portabel

Discovery dan clarify memakai tool pertanyaan terstruktur yang disediakan harness, dengan satu kontrak portabel (`references/question-tools.md`) agar bank soal yang sama berfungsi di semua harness:

| Harness | Tool pertanyaan | Flag multi-select |
|---|---|---|
| OpenCode | `question` | `multiple` |
| Claude Code | `AskUserQuestion` | `multiSelect` |
| Codex CLI / IDE | `request_user_input` | — (checklist teks; tool bisa dibatasi mode plan) |
| Cursor | `AskQuestion` | `allow_multiple` / `allowMultiple` |
| GitHub Copilot (VS Code) | `askQuestions` / `vscode_askQuestions` | `multiSelect` |
| Gemini CLI | `ask_user` | `multiSelect` |
| Antigravity | `ask_question` | `is_multi_select` |
| Cline / Roo / Kilo | `ask_followup_question` | — (satu pertanyaan per call) |
| Harness tanpa tool pertanyaan | daftar bernomor teks | checklist teks |

Batas kanonik mengikuti harness paling ketat: **maksimal 3 pertanyaan per call**, header ≤12 karakter (bila tool punya field header), 2–3 opsi (2–4 untuk multi-select), label 1–5 kata, opsi rekomendasi di urutan pertama, dan deskripsi satu baris yang terpisah. Pertanyaan memakai bahasa pesan pertama, lalu bahasa output pilihan Q0.2 setelah dijawab. Free text tetap tersedia lewat field "Other" bawaan tool atau fallback; jangan menambah opsi `Other` manual bila UI sudah menyediakannya. Kalau tool tidak ada, nonaktif, gagal validasi, atau auto-skip tanpa jawaban user, batch yang sama ditanyakan ulang sebagai daftar bernomor teks — jawaban hasil auto-generate tidak pernah dicatat. `tests/check-question-bank.pl` menegakkan batas ini pada `references/discovery.md` di CI.

## Install

### OpenCode

Global (tersedia di semua proyek):

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.config/opencode/skills/project-blueprint
```

Project-local:

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  .opencode/skills/project-blueprint
```

Bisa juga menyimpan repo di path lain dan mendaftarkannya di `opencode.jsonc`:

```jsonc
{
  "skills": ["~/path/to/project-blueprint"]
}
```

### Slash command (`/project-blueprint`)

Repo ini menyertakan `commands/project-blueprint.md`. Salin ke direktori commands, lalu jalankan `/project-blueprint <permintaanmu>`; command memuat skill ini dan meneruskan permintaanmu sebagai `$ARGUMENTS`.

OpenCode global (setelah skill terpasang global):

```sh
mkdir -p ~/.config/opencode/commands
cp ~/.config/opencode/skills/project-blueprint/commands/project-blueprint.md \
  ~/.config/opencode/commands/
```

OpenCode project-local: salin `commands/project-blueprint.md` ke `.opencode/commands/`. Claude Code global atau project-local: salin file yang sama ke `~/.claude/commands/` atau `.claude/commands/`. Harness lain bisa menempelkan isi command ke custom prompt-nya atau memakai bahasa natural.

### Claude Code

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.claude/skills/project-blueprint
```

### Harness lain

Salin folder ini ke direktori skill harness (harness apa pun yang mendukung `SKILL.md` dengan YAML frontmatter):

| Harness | Direktori skill global |
|---|---|
| Codex | `~/.agents/skills/` |
| Cursor | `~/.cursor/skills/` atau `~/.agents/skills/` |
| GitHub Copilot | `~/.copilot/skills/` atau `~/.agents/skills/` |
| Gemini CLI | `~/.gemini/skills/` atau `~/.agents/skills/` |
| Antigravity | `~/.gemini/config/skills/` (atau `.agents/skills/` di workspace) |

Tidak ada dependensi runtime selain `bash` dan `perl` untuk script scaffold dan validator, plus `git` untuk pengecekan tracked-secret.

### Cek instalasi

Jalankan doctor untuk memverifikasi file skill, template, command, dan tool yang dibutuhkan:

```sh
bash ~/.config/opencode/skills/project-blueprint/scripts/doctor.sh
# atau arahkan ke proyek hasil generate:
bash ~/.config/opencode/skills/project-blueprint/scripts/doctor.sh /path/to/project
```

Baris terakhirnya `Result: OK`. File, tool, atau pengecekan proyek yang hilang akan mencetak `FAIL:` beserta alasannya dan exit code 1.

## Pemakaian

Panggil skill dengan bahasa natural, misalnya:

- "Mulai proyek baru: aplikasi manajemen inventaris untuk UMKM."
- "Mulai proyek kecil pakai mode lean: aplikasi catatan penjualan."
- "Desain di Figma sudah ada — buatkan dokumen dan rencana build-nya."
- "Dokumentasikan repo yang sudah ada ini dan rencanakan fase berikutnya."
- "Buatkan PRD, ERD, dan arsitektur untuk project ini."
- "Pecah development jadi fase dan mulai fase 1."
- "Verifikasi kesiapan deploy aplikasi ini."

Untuk menjalankan scaffold secara manual, arahkan `SKILL_DIR` ke folder yang berisi `SKILL.md` dan `PROJECT_DIR` ke lokasi proyek. Pilih satu mode.

```sh
bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "Nama Proyek" --mode full
# Untuk Lean, gunakan --mode lean sejak awal.
```

### Command cheat sheet

Setel dua path ini sekali; scaffold mencetak keduanya.

```sh
SKILL_DIR="$HOME/.config/opencode/skills/project-blueprint"
PROJECT_DIR="$HOME/projects/my-app"
STAGE=1
PHASE=phase-01-setup.md
```

| Tugas | Command |
|---|---|
| Cek instalasi atau proyek | `bash "$SKILL_DIR/scripts/doctor.sh" "$PROJECT_DIR"` |
| Scaffold proyek | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "Nama Proyek" --mode full` |
| Scaffold proyek kecil | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "Nama Proyek" --mode lean` |
| Validasi tahap berjalan | `bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"` |
| Daftar asumsi dan pertanyaan terbuka | `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"` |
| Siapkan kesiapan eksekusi | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare` |
| Cek kesiapan akhir sebelum coding | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"` |
| Cek closeout setelah semua fase Done | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| Cek perubahan upgrade template | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR" --dry-run` |
| Perbarui template dan tulis `*.blueprint-new` untuk file yang diedit | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR"` |
| Lacak requirement → task → test → bukti | `bash "$SKILL_DIR/scripts/trace-report.sh" "$PROJECT_DIR" --strict` |

## Glosarium

[references/glossary.md](references/glossary.md) memetakan setiap dokumen, peran agent, marker, gate, ID, dan status ke bahasa yang mudah dipahami. Kode yang paling sering muncul:

| Kode | Arti |
|---|---|
| `G1-11` / `G1-12` / `G1-13` | Sign-off bertahap selesai / consistency check bersih / checklist requirement sudah direview |
| `G1-14` / `G1-15` | Kesiapan eksekusi terkonfirmasi / requirement web launch terdokumentasi |
| `VR-10` / `VR-11` / `VR-12` | Sign-off deployment / converge akhir / audit memory (Gate 2) |
| `WR-01` / `PD-09` | Checklist web launch selesai / cek ulang web live setelah deploy |
| `PRE-xxx` / `CHK-xxx` / `WL-xx` | Cek pre-execution / cek kualitas requirement / cek web launch |
| `CR-xx` / `CT-xx` / `SH-xx` | Change request / task convergence / handoff sesi |
| `[NEEDS CLARIFICATION]` / `[ASSUMPTION]` | Hal kritikal yang harus ditanya / default yang harus dikonfirmasi user |

## Troubleshooting

| Gejala | Yang harus dilakukan |
|---|---|
| Pertanyaan muncul sebagai daftar teks bernomor, bukan kartu pilihan | Harness-mu tidak punya tool pertanyaan terstruktur atau pemanggilannya gagal; fallback ini normal. Balas dengan huruf, label, atau jawabanmu sendiri |
| `default` tidak menjawab bahasa output atau integrasi | Pertanyaan itu memang tanpa default; jawab secara eksplisit |
| `README.md`, `AGENTS.md`, atau dokumen yang sudah ada tidak diubah scaffold | File yang ada sengaja dipertahankan. Pakai `FORCE=1` hanya dengan persetujuan eksplisit kalau memang ingin menimpanya |
| Scaffold baru gagal di `validate-docs.sh` karena placeholder | Wajar: template berisi marker `[Fill: ...]` sampai AI mengisinya |
| `preflight.sh` mengembalikan `NOT READY` | Baca baris `ERROR:` pertama, perbaiki catatan itu, lalu jalankan ulang. Script ini tidak pernah menggantikan konfirmasi user |
| `preflight.sh` bilang status fase aktif `Done` setelah fase terakhir | Jalankan cek closeout: `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| `validate-docs.sh` memberi peringatan `not a git repository` | Inisialisasi Git di proyek (`git init`) agar cek tracked-secret dan CI berjalan |
| `doctor.sh` melaporkan file atau tool yang hilang | Clone ulang skill dan pasang requirement yang kurang (`bash`, `perl`, atau `git`) |
| Salah pilih bahasa output | Bilang eksplisit ke AI; AI memperbarui `Output language` di `docs/00-index.md` dan melanjutkan dengan bahasa baru |
| Ingin lebih sedikit dokumen | Pilih Lean mode di Round 0 atau pakai `--mode lean`. Upgrade nanti berupa change request `CR-xx` |
| `upgrade.sh` membuat file `*.blueprint-new` | File itu diedit setelah scaffold atau berasal dari scaffold lama tanpa `.project-blueprint.json`; file aslinya tidak disentuh. Gabungkan template baru secara manual, lalu hapus salinan `.blueprint-new` |
| `trace-report.sh --strict` gagal karena warning | Tambahkan trace yang kurang (tag task, test case, link BR → FR) atau jalankan tanpa `--strict` untuk melihat warning saja. Baris NFR bertanda `N/A` sudah dilaporkan sebagai `N/A` |

## Struktur repo

```text
project-blueprint/
├── SKILL.md
├── QUICKSTART.md
├── QUICKSTART.id.md
├── commands/
│   └── project-blueprint.md
├── README.md
├── README.id.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── LICENSE
├── VERSION
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── pages.yml
├── scripts/
│   ├── lib/
│   │   ├── BlueprintManifest.pm
│   │   ├── BlueprintScan.pm
│   │   ├── scan_docs.pl
│   │   ├── preflight_checks.pl
│   │   ├── upgrade_project.pl
│   │   └── trace_report.pl
│   ├── scaffold.sh
│   ├── upgrade.sh
│   ├── doctor.sh
│   ├── validate-docs.sh
│   ├── review-digest.sh
│   ├── trace-report.sh
│   └── preflight.sh
├── examples/
│   ├── README.md
│   └── link-checker/
├── site/
│   ├── index.html
│   ├── id/index.html
│   ├── assets/
│   ├── robots.txt
│   ├── sitemap.xml
│   └── llms.txt
├── tests/
│   ├── smoke.sh
│   ├── regression.pl
│   ├── check-question-bank.pl
│   └── check-site.pl
└── references/
    ├── glossary.md
    ├── discovery.md
    ├── question-tools.md
    ├── clarify.md
    ├── consistency-check.md
    ├── converge.md
    ├── scope-guard.md
    ├── memory-protocol.md
    ├── security-baseline.md
    ├── security-gates.md
    ├── phase-planning.md
    ├── integrations.md
    ├── checklists/
    │   ├── requirements.md
    │   ├── pre-execution.md
    │   └── web-launch.md
    ├── vibe-coding/
    │   ├── README.md
    │   └── 00-project-rules.md ... 20-roadmap.md
    ├── scaffold/
    │   ├── AGENTS.md
    │   ├── README.md
    │   ├── agents-readme-lean.md
    │   ├── .env.example
    │   └── gitignore
    └── document-templates/
        ├── 00-index.md
        └── 01-brd.md ... 14-drp.md
```

## Development

```sh
# Cek sintaks
for file in scripts/*.sh tests/*.sh; do bash -n "$file" || exit 1; done
for file in scripts/lib/*.pm scripts/lib/*.pl tests/*.pl; do perl -Iscripts/lib -c "$file" || exit 1; done

# Smoke test (scaffold + validator + review digest + preflight + bank soal + landing site, butuh bash, perl, git)
bash tests/smoke.sh

# Cek batas bank soal saja
perl tests/check-question-bank.pl references/discovery.md

# Cek SEO dan aset statis landing site saja
perl tests/check-site.pl site

# Lint Markdown (opsional di lokal, dijalankan di CI)
npx --yes markdownlint-cli2@0.24.2 "**/*.md" "#node_modules"
```

Lihat [`CONTRIBUTING.md`](CONTRIBUTING.md) untuk aturan kontribusi dan [`CHANGELOG.md`](CHANGELOG.md) untuk riwayat rilis.

Landing site di [`site/`](site/) di-deploy ke GitHub Pages lewat `.github/workflows/pages.yml`; cek statis yang sama juga berjalan di CI.

## Requirements

- `bash`
- `perl` (sudah tersedia di macOS dan sebagian besar distribusi Linux)
- `git` untuk pengecekan tracked-secrets di `validate-docs.sh`

## Dukung proyek ini

Project Blueprint gratis dan berlisensi MIT, dan terus membaik seiring gue belajar. Kalau skill ini membantu kamu merencanakan sesuatu yang nyata — atau kamu cuma mau semangatin rilis berikutnya — kamu bisa dukung gue di Sociabuzz. Tiap dukungan jadi bahan bakar buat terus naik level dan bikin tools yang lebih baik.

[Dukung di Sociabuzz ↗](https://sociabuzz.com/devankaptra/tribe)

## License

MIT — lihat [LICENSE](LICENSE).
