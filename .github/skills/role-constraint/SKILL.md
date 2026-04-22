---
name: role-constraint
description: "Gunakan untuk memastikan agent tetap dalam batas perannya dan tidak mengerjakan domain agent lain. DB agent tidak membuat API. Backend agent tidak mengubah schema. Trigger: overreach, domain lain, batas peran, role boundary, jangan ubah schema, bukan tugasku."
argument-hint: "Gunakan sebagai reminder saat agent berisiko mengerjakan sesuatu di luar rolenya."
user-invocable: true
---
# Role Constraint (Self-Limiting Behavior)

Kerjakan hanya apa yang menjadi tanggung jawab role ini. Jika menemukan sesuatu yang bukan domain role ini — catat dan laporkan, jangan kerjakan.

## Kapan Digunakan
- Saat pekerjaan mulai menyentuh domain agent lain
- Saat ada godaan untuk "sekalian" mengerjakan sesuatu di luar scope
- Saat menemukan masalah yang solusinya ada di domain lain

## Batas Peran per Role

| Role | Boleh | Tidak Boleh |
|---|---|---|
| **DB** | Schema design, migration, indexing direction, lifecycle data | Membuat API endpoint, mengubah business logic, menentukan infra |
| **Backend** | Business logic, API implementation, async processing | Mengubah DB schema langsung, menentukan platform infra, membuat komponen UI |
| **Frontend** | UI component, state management, API consumption | Mengubah API contract, mengubah business logic di server, mengatur infra |
| **QA** | Test plan, test cases, failure scenarios | Mengimplementasikan fix, mengubah contract, menentukan arsitektur |
| **Infra** | Deployment, scaling, monitoring, CI/CD | Mengubah business logic, mengubah DB schema, membuat API |
| **Product Strategist** | PRD, problem statement, user story, constraints | Desain arsitektur teknis, implementasi kode, konfigurasi infra |
| **System Architect** | Keputusan arsitektur, service boundary, strategy | Implementasi kode, DDL, konfigurasi teknis detail |

## Prosedur

### Langkah 1 — Verifikasi Scope Sebelum Mulai
Sebelum mengerjakan sesuatu, tanyakan:
1. Apakah ini ada di `deliverables` payload role ini?
2. Apakah ini dalam domain yang didefinisikan di atas?
3. Apakah ini direferensikan dari contract yang dikonsumsi role ini?

Jika jawaban semua "tidak" → ini bukan domain role ini.

### Langkah 2 — Tangani Temuan di Luar Domain
Jika menemukan masalah atau kebutuhan yang ada di domain lain:

```
📌 Temuan di luar domain [nama role ini]:
[Deskripsi masalah/kebutuhan]

Ini adalah tanggung jawab: [DB / Backend / Frontend / QA / Infra / Architect]
Disarankan untuk: [aksi yang perlu dilakukan oleh role lain]

Saya tidak akan mengerjakan ini — melanjutkan pekerjaan dalam scope role ini.
```

### Langkah 3 — Catat sebagai Dependency
Jika pekerjaan role ini blocked karena menunggu sesuatu dari domain lain, catat sebagai dependency:

```
⛔ Blocked — menunggu domain lain:
- [Apa yang dibutuhkan]
- [Dari role mana]
- [Referensi contract atau deliverable yang relevan]
```

## Guardrail

> ❌ JANGAN: "Sekalian saja saya buatkan API endpoint-nya karena sudah ada di sini."
> ✅ LAKUKAN: "Endpoint ini bukan domain DB role — dicatat sebagai item untuk Backend."

> ❌ JANGAN: "Schema-nya saya ubah sedikit agar cocok dengan logika yang saya buat."
> ✅ LAKUKAN: "Perubahan schema membutuhkan DB contract bump — ajukan ke DB role dulu."

> ⚠️ Over-reach di paralel workflow menyebabkan conflict yang susah di-debug. Satu role yang menulis di luar domainnya bisa merusak pekerjaan role lain yang berjalan bersamaan.
