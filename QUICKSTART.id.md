# Project Blueprint — Mulai Cepat

[English](QUICKSTART.md) | Bahasa Indonesia

Baru pertama kali? Ini jalur singkat dari instalasi sampai blueprint pertama. Butuh sekitar lima menit untuk memasang skill dan menjawab pertanyaan pertama. Untuk referensi lengkap, lihat [README.id.md](README.id.md); untuk istilah dan kode ID, lihat [references/glossary.md](references/glossary.md).

## Yang kamu dapat

Project Blueprint membuat agent AI coding merancang bersama kamu **sebelum** menulis kode. Blueprint yang selesai berisi:

- 14 dokumen proyek plus `docs/00-index.md` (atau set Lean untuk proyek kecil).
- Agent pack vibe coding 21 dokumen di `docs/agents/` plus `AGENTS.md`.
- Tiga checklist: kualitas requirement, kesiapan eksekusi, dan kesiapan web launch.
- Rencana fase dengan task yang bisa dilacak, urutan tests-first, security gate, default efisiensi kode (pakai ulang dulu, diff terkecil yang terbaca, tanpa kode "berbau AI" yang membengkak), dan project memory append-only.

Semua mode mempertahankan security gate dan checkpoint persetujuan user yang sama.

## Mulai dalam 3 langkah

### 1. Pasang skill

OpenCode (global, bisa dipakai di semua proyek):

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.config/opencode/skills/project-blueprint
```

Claude Code (global):

```sh
git clone https://github.com/ZeeMaicee/project-blueprint.git \
  ~/.claude/skills/project-blueprint
```

Harness lain: salin folder ini ke direktori skills harness-mu (lihat tabel harness di [README.id.md](README.id.md#install)).

### 2. Tambahkan slash command (disarankan)

OpenCode:

```sh
mkdir -p ~/.config/opencode/commands
cp ~/.config/opencode/skills/project-blueprint/commands/project-blueprint.md \
  ~/.config/opencode/commands/
```

Claude Code: salin `commands/project-blueprint.md` ke `~/.claude/commands/`. Alternatif per proyek adalah `.opencode/commands/` dan `.claude/commands/`.

### 3. Mulai blueprint

Buka sesi proyekmu lalu jalankan salah satu:

```text
/project-blueprint Mulai proyek baru: aplikasi manajemen stok untuk UMKM
/project-blueprint Start a new project: a booking web app for a small studio
/project-blueprint Dokumentasikan repo yang sudah ada ini dan rencanakan fase berikutnya
```

Prompt bahasa natural juga bisa, misalnya "gunakan skill project-blueprint untuk membuat PRD dan ERD aplikasi kasir". Command dan skill hanya Markdown biasa; tidak butuh runtime tambahan.

Kapan pun ada yang terasa janggal, cek instalasi:

```sh
bash ~/.config/opencode/skills/project-blueprint/scripts/doctor.sh
```

Command ini mencetak `Result: OK` kalau skill, template, dan tool yang dibutuhkan tersedia.

## Apa yang terjadi setelah mulai

| Langkah | Yang dilakukan AI | Yang kamu lakukan |
|---|---|---|
| Round 0 | Menanyakan mode proyek (Q0.1) dan bahasa output (Q0.2) sekaligus | Pilih mode dan `Bahasa Indonesia` atau `English`; keduanya tidak pernah ditebak |
| Discovery | Bertanya dalam round singkat maksimal 3 pertanyaan dengan opsi pilihan; mencatat desain, dokumen, kode, stack, compliance, dan tujuan web yang sudah ada | Jawab, tulis opsi sendiri, atau balas `default` untuk opsi rekomendasi di round itu |
| Scaffold | Mengonfirmasi ringkasan, membuat `docs/`, `AGENTS.md`, `.env.example`, dan checklist | Tinjau ringkasan dan folder yang dihasilkan |
| Stage 1–3 | Mengisi satu tahap dalam satu waktu: business scope → requirements & architecture → quality & delivery. Setelah tiap tahap: clarify, validator, digest, lalu ringkasan yang jelas | Baca ringkasan tahap dan temuannya, lalu setujui, minta perubahan, atau paraf keputusan |
| Stage 4 | Menulis agent pack, rencana fase, dan checklist requirement; menjalankan consistency check penuh | Tinjau execution pack dan checklist requirement milik reviewer |
| Kesiapan eksekusi | Menyiapkan checklist pre-execution, lalu meminta konfirmasi `G1-14` | Konfirmasi kesiapan; AI wajib mendapat `READY` dari `preflight.sh` sebelum coding |
| Build & rilis | Menjalankan satu fase dalam satu waktu, menjalankan test, memperbarui memory, menyelaraskan kode dan dokumen, lalu Gate 2 sebelum deploy dan Gate 3 setelah deploy | Setujui fase, konfirmasi bukti, dan setujui change request apa pun |

AI tidak pernah menyajikan 14 dokumen sekaligus, tidak mulai coding sebelum keempat tahap Approved dan `preflight.sh` mengembalikan `READY`, dan tidak pernah melemahkan security gate.

## Cara menjawab pertanyaan

- Pakai opsi pilihan saat harness menampilkannya; jawaban bebas selalu diterima.
- Balas `default` untuk memakai opsi rekomendasi di semua pertanyaan round saat ini.
- Balas `default untuk sisanya` (atau `default for the rest`) untuk memakai opsi rekomendasi di semua round berikutnya **kecuali Round 4 (integrasi opsional) dan Q0.2 (bahasa output)**.
- Pertanyaan tanpa opsi rekomendasi tetap butuh jawaban eksplisit: bahasa output, desain/dokumen/kode yang sudah ada, data sensitif, compliance, timeline rilis, target deploy, dan integrasi opsional.
- Round 4 bertanya terpisah sebelum memasang `ui-ux-pro-max` atau `security-audit`; diam atau "default" tidak pernah memberi izin.

## Pilih jalurmu

| Tujuanmu | Mulai dengan | Yang terjadi |
|---|---|---|
| Mulai dari ide | `/project-blueprint Mulai proyek baru: …` | Discovery Full atau Lean, lalu dokumen bertahap |
| Melanjutkan repo yang sudah ada | `/project-blueprint Dokumentasikan dan kembangkan repo ini: …` (jalankan dari root repo) | File yang ada dilewati dan tidak pernah ditimpa; kode, skema, API, dan test saat ini menjadi baseline as-is |
| Memakai desain atau brand yang sudah ada | Sertakan link Figma, screenshot, atau brand guide di pesanmu | Desain yang ada menjadi sumber kebenaran visual di `09-uiux-spec.md`; tidak didesain ulang |
| Melanjutkan pekerjaan sebelumnya | `/project-blueprint Lanjutkan blueprint ini` | Membaca `docs/00-index.md`, checklist, dan project memory, lalu menyebut langkah berikutnya |
| Hanya membuat dokumen tertentu | `/project-blueprint Buatkan PRD, ERD, dan arsitektur untuk ide ini` | Menjalankan discovery, lalu mengisi dokumen yang diminta di dalam alur bertahap |
| Merencanakan atau mengeksekusi fase | `/project-blueprint Pecah pekerjaan jadi fase dan siapkan fase 1` | Mengecek sign-off tahap, menyusun rencana fase, menyiapkan kesiapan, dan menunggu `G1-14` |
| Memeriksa kesiapan deploy | `/project-blueprint Verifikasi kesiapan deploy proyek ini` | Menjalankan consistency review, cek Gate 2, dan (untuk UI web) checklist web launch |

## Kapan jangan pakai

Lewati Project Blueprint, atau pakai Lean mode saja, untuk script sekali pakai atau spike, perbaikan kecil di repo yang sudah ada, proyek yang tidak akan diimplementasikan, proses yang sudah diwajibkan organisasimu, sertifikasi hukum atau SLA uptime, atau pipeline otonom tanpa manusia yang bisa memberi sign-off. Daftar lengkapnya ada di [README.id.md](README.id.md#kapan-jangan-pakai). Untuk melihat proyek Lean mode yang sudah jadi sebelum memulai proyekmu, baca [`examples/link-checker`](examples/link-checker) dan [`examples/README.md`](examples/README.md).

## Di mana semua file berada

| Lokasi | Isinya |
|---|---|
| `docs/00-index.md` | Dasbor kamu: project brief, kontrak scope, sign-off tahap, keputusan yang perlu dikonfirmasi, coverage map, dan gate |
| `docs/01-brd.md` … `docs/14-drp.md` | Dokumen proyek, diisi dalam empat tahap berurutan |
| `docs/agents/14-project-memory.md` | Memory append-only: keputusan, pelajaran, constraint, dan handoff sesi |
| `docs/phases/` | File fase bernomor dengan task, acceptance criteria, dan security check |
| `docs/checklists/` | Kualitas requirement (milik reviewer), kesiapan eksekusi, dan kesiapan web launch |
| `AGENTS.md` | Instruksi yang pertama dibaca AI di setiap sesi pada proyek hasil generate |

## Command sehari-hari

Setel dua path berikut sekali saja; scaffold mencetak keduanya.

```sh
SKILL_DIR="$HOME/.config/opencode/skills/project-blueprint"
PROJECT_DIR="$HOME/projects/my-app"
```

| Tugas | Command |
|---|---|
| Cek instalasi atau proyek | `bash "$SKILL_DIR/scripts/doctor.sh" "$PROJECT_DIR"` |
| Scaffold proyek | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "My App" --mode full` |
| Scaffold proyek kecil | `bash "$SKILL_DIR/scripts/scaffold.sh" "$PROJECT_DIR" "My App" --mode lean` |
| Validasi tahap berjalan | `bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage 1` |
| Daftar asumsi dan pertanyaan terbuka | `bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage 1` |
| Siapkan kesiapan eksekusi | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase phase-01-setup.md --prepare` |
| Cek kesiapan akhir sebelum coding | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase phase-01-setup.md` |
| Cek closeout setelah semua fase Done | `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| Cek perubahan upgrade template | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR" --dry-run` |
| Perbarui template (file yang diedit masuk ke `*.blueprint-new`) | `bash "$SKILL_DIR/scripts/upgrade.sh" "$PROJECT_DIR"` |
| Lacak requirement → task → test → bukti | `bash "$SKILL_DIR/scripts/trace-report.sh" "$PROJECT_DIR" --strict` |

## Troubleshooting

| Gejala | Yang harus dilakukan |
|---|---|
| Pertanyaan muncul sebagai daftar teks bernomor, bukan kartu pilihan | Harness-mu tidak punya tool pertanyaan terstruktur atau pemanggilannya gagal; fallback ini normal. Balas dengan huruf, label, atau jawabanmu sendiri |
| `default` tidak menjawab bahasa output atau integrasi | Pertanyaan itu memang tanpa default. Jawab secara eksplisit |
| Scaffold membiarkan `README.md`, `AGENTS.md`, atau dokumen yang sudah ada | File yang ada sengaja dipertahankan. Pakai `FORCE=1` hanya dengan persetujuan eksplisit kalau memang ingin menimpanya |
| Scaffold baru gagal di `validate-docs.sh` karena placeholder | Wajar: template berisi marker `[Fill: ...]` sampai AI mengisinya |
| `preflight.sh` mengembalikan `NOT READY` | Baca baris `ERROR:` pertama, perbaiki catatan itu, jalankan ulang. Script ini tidak pernah menggantikan konfirmasi user |
| `preflight.sh` bilang status fase aktif `Done` setelah fase terakhir | Jalankan cek closeout: `bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --closeout` |
| `validate-docs.sh` memberi peringatan `not a git repository` | Inisialisasi Git di proyek (`git init`) agar cek tracked-secret dan CI berjalan |
| `doctor.sh` melaporkan file atau tool yang hilang | Clone ulang skill dan pasang requirement yang kurang (`bash`, `perl`, atau `git`) |
| Salah pilih bahasa output | Bilang eksplisit ke AI; AI memperbarui `Output language` di `docs/00-index.md` dan melanjutkan dengan bahasa baru |
| Ingin lebih sedikit dokumen | Pilih Lean mode di Round 0 atau pakai `--mode lean`. Upgrade nanti berupa change request `CR-xx` |
| `upgrade.sh` membuat file `*.blueprint-new` | File itu diedit setelah scaffold atau berasal dari scaffold lama tanpa `.project-blueprint.json`; file aslinya tidak disentuh. Gabungkan manual, lalu hapus salinan `.blueprint-new` |
| `trace-report.sh --strict` gagal karena warning | Tambahkan trace yang kurang (tag task, test case, link BR → FR) atau jalankan tanpa `--strict` untuk melihat warning saja |

## Pelajari lebih lanjut

- [README.id.md](README.id.md) — referensi lengkap fitur, mode, instalasi, dan command.
- [references/glossary.md](references/glossary.md) — peta istilah dokumen, ID, gate, marker, dan status dalam bahasa sederhana.
- [`examples/link-checker`](examples/link-checker) dan [`examples/README.md`](examples/README.md) — proyek Lean mode jadi yang bisa dibaca dan diverifikasi dengan `validate-docs.sh`, `preflight.sh --closeout`, `trace-report.sh --strict`, dan `upgrade.sh --dry-run`.
- [SKILL.md](SKILL.md) — alur kerja yang diikuti agent.
- [references/discovery.md](references/discovery.md) — bank pertanyaan lengkap.
- [references/consistency-check.md](references/consistency-check.md), [references/converge.md](references/converge.md), dan [references/security-gates.md](references/security-gates.md) — detail kualitas dan gate.
