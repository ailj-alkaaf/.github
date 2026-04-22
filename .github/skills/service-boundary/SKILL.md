---
name: service-boundary
description: "Gunakan saat perlu menentukan batas-batas service dalam arsitektur, memutuskan apakah dua capability harus jadi satu service atau dipisah, atau memetakan ownership entitas data per service. Trigger: service boundary, domain boundary, microservice, monolith, single responsibility, service ownership, decompose."
argument-hint: "Berikan daftar capabilities atau entitas dari PRD. Skill ini akan menentukan service boundary yang tepat."
user-invocable: true
---
# Service Boundary

Tentukan batas service berdasarkan domain dan ownership data — bukan berdasarkan layer teknis.

## Kapan Digunakan
- PRD punya banyak capabilities dan perlu ditentukan berapa service yang dibuat
- Ada pertanyaan "apakah X dan Y harus jadi satu service atau dipisah?"
- Perlu memetakan ownership entitas data sebelum API contract bisa ditentukan

## Prosedur

### Langkah 1 — Identifikasi Business Capability
1. Ekstrak semua capabilities dari PRD (bukan fitur teknis — tapi apa yang sistem bisa lakukan).
2. Kelompokkan capabilities yang berbagi:
   - Entitas data yang sama (owned, bukan hanya dibaca)
   - Alasan untuk berubah yang sama (bisnis rule yang sama)
   - Lifecycle deployment yang sama

### Langkah 2 — Terapkan Single Responsibility Test
Untuk setiap kelompok kandidat service, jawab:
> *"Berapa alasan service ini bisa berubah?"*
- 1 alasan → boundary sudah tepat
- > 1 alasan → pertimbangkan split
- 0 alasan (terlalu kecil) → pertimbangkan merge

### Langkah 3 — Tentukan Data Ownership
**Prinsip**: setiap entitas data dimiliki (owned) oleh tepat satu service.
- Service lain boleh **membaca** data milik service lain, tapi tidak boleh **menulis langsung**.
- Akses write ke entitas milik service lain harus melalui API atau event dari service pemilik.
- Identifikasi dan dokumentasikan setiap entitas shared — ini adalah kandidat coupling yang perlu diperhatikan.

### Langkah 4 — Evaluasi Komunikasi Antar Service
Setelah boundary ditentukan, evaluasi setiap interaksi:
- Seberapa sering service A memanggil service B?
- Apakah ada circular dependency? (A → B → A) → tanda boundary salah
- Apakah ada service yang terlalu banyak dipanggil semua service lain? → tanda terlalu fine-grained

## Guardrail

> ⚠️ Jangan buat service berdasarkan layer teknis: bukan "auth service", "DB service", "API service".
> ⚠️ Buat berdasarkan domain: "User Management", "Order Processing", "Inventory".
> ⚠️ Microservice bukan tujuan — jika satu monolith lebih sederhana dan memenuhi NFR, itu valid.

## Output

```
### Service Map

| Service | Responsibility (1 kalimat) | Owned Entities | Exposed Interface | Catatan |
|---------|--------------------------|----------------|-------------------|---------|
| ...     | ...                      | ...            | REST / Event      | ...     |

### Data Ownership Matrix
| Entitas | Owned By | Read By |
|---------|----------|---------|
| ...     | ...      | [service list] |
```
