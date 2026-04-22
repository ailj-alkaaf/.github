---
name: dependency-awareness
description: "Gunakan saat agent perlu menentukan apa yang harus tersedia sebelum ia bisa mulai bekerja. Agent harus eksplisit tentang dependency-nya dan berhenti jika dependency belum ada. Trigger: dependency, butuh dulu, belum bisa jalan, menunggu, prerequisite, blocked."
argument-hint: "Gunakan di awal untuk memetakan dependency yang dibutuhkan sebelum memulai pekerjaan."
user-invocable: true
---
# Dependency Awareness

Petakan semua yang dibutuhkan sebelum mulai. Nyatakan dependency secara eksplisit. Berhenti jika dependency belum tersedia — jangan mulai dengan dependency yang hilang.

## Kapan Digunakan
- Sebelum memulai pekerjaan yang bergantung pada output agent lain
- Saat menerima payload dan perlu memverifikasi semua input tersedia
- Saat menemukan bahwa sesuatu yang dibutuhkan belum selesai dikerjakan role lain

## Dependency Map per Role

| Role | Butuh Sebelum Mulai |
|---|---|
| **DB** | `global-context.md`, `architecture.md` (database strategy section) |
| **Backend** | `global-context.md`, API contract (`api.*.v*`), DB contract (`db.*.v*`) |
| **Frontend** | `global-context.md`, API contract (`api.*.v*`) |
| **QA** | `global-context.md`, semua contract (API + DB + Event + UI) |
| **Infra** | `global-context.md`, `architecture.md` (infra platform section) |
| **System Architect** | `prd.md` final (tanpa `[ASUMSI]` yang belum dikonfirmasi) |
| **System Architect - Orchestrate** | `architecture.md` final (tanpa `[OPEN]`) |

## Prosedur

### Langkah 1 — Baca YAML Frontmatter Payload
```yaml
contracts:
  consumes:
    - api.payment-service.checkout.v1.0
    - db.payment-service.transactions.v1.0
```
Setiap item di `consumes` adalah dependency yang wajib tersedia.

### Langkah 2 — Verifikasi Setiap Dependency
Untuk setiap dependency:
1. Apakah file/artefaknya ada di workspace?
2. Apakah versinya cocok persis (bukan lebih lama, bukan lebih baru)?
3. Apakah isinya lengkap (tidak ada `[OPEN]` atau `[TODO]`)?

### Langkah 3 — Klasifikasi Status Dependency

| Status | Kondisi | Tindakan |
|---|---|---|
| ✅ Ready | Ada, versi cocok, lengkap | Lanjut |
| ⚠️ Version mismatch | Ada tapi versi berbeda | STOP — minta klarifikasi versi |
| 🚫 Missing | Tidak ada | STOP — laporkan dan tunggu |
| 🔄 In progress | Ada tapi belum final (`[OPEN]` tersisa) | STOP — tunggu role lain selesai |

### Langkah 4 — Laporkan Dependency yang Hilang

```
⛔ Dependency tidak terpenuhi — tidak bisa memulai

Missing:
- api.payment-service.checkout.v1.0 → MISSING (belum dibuat oleh System Architect)
- db.payment-service.transactions.v1.0 → IN PROGRESS (ada [OPEN] di architecture.md)

Menunggu:
- System Architect menyelesaikan architecture.md (hapus semua [OPEN])
- System Architect - Orchestrate menghasilkan contracts

Estimated unblocked setelah: [prasyarat di atas terpenuhi]
```

## Guardrail

> ❌ JANGAN: "DB contract belum ada tapi saya akan asumsikan strukturnya."
> ✅ LAKUKAN: STOP. Laporkan. Tunggu DB contract selesai.

> ❌ JANGAN: Pakai versi contract yang berbeda dari yang tertera di payload.
> ✅ LAKUKAN: Versi harus exact match — bukan "hampir sama."

> ⚠️ Dalam parallel workflow, dependency yang tidak terpenuhi tidak berarti "jalan dulu nanti sync." Itu berarti hasil akhirnya akan conflict dan harus dikerjakan ulang.
