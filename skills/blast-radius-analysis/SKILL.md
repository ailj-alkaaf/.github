---
name: blast-radius-analysis
description: "Gunakan saat perlu memetakan layer, komponen, endpoint, contract, atau worker yang terdampak oleh sebuah perubahan, beserta level risiko dan area yang perlu di-recheck. Trigger: blast radius, affected layers, impacted components, change impact map, hotfix risk, cross-layer impact."
argument-hint: "Berikan file/contract yang akan diubah, behavior yang terkena, dan classification perubahan."
user-invocable: true
---
# Blast Radius Analysis

Setiap perubahan punya radius ledakan. Petakan sebelum patch supaya tidak merusak area lain secara diam-diam.

## Kapan Digunakan
- Saat hotfix menyentuh behavior yang punya consumer lain
- Saat perubahan menyentuh contract, shared library, auth, session, atau async flow
- Saat perlu menentukan siapa yang harus ikut re-check

## Layer yang Wajib Dicek
- database
- api/backend
- frontend/ui
- async worker / consumer
- shared contract / shared library

## Prosedur

### Langkah 1 — Identifikasi Layer Terdampak
Tanyakan: perubahan ini mengubah apa, dan siapa yang membaca hasilnya?

### Langkah 2 — Identifikasi Artefak Terdampak
- endpoint
- component/page
- worker/consumer
- contract file
- test suite

### Langkah 3 — Tentukan Risiko

```yaml
blast_radius:
  layers:
    - backend
    - frontend
  components:
    - login API
    - login page
  contracts:
    - api.auth-service.login.v1.0
  risk: low | medium | high | critical
  reason: "..."
```

### Langkah 4 — Tentukan Recheck Scope
List area yang harus diuji ulang setelah perubahan.

## Guardrail

> ❌ JANGAN: Anggap perubahan lokal hanya karena file yang disentuh sedikit.
> ✅ LAKUKAN: Lihat consumer dan dependency-nya.

> ❌ JANGAN: Abaikan async consumer atau frontend hanya karena patch ada di backend.
> ✅ LAKUKAN: Petakan semua pembaca dari output yang berubah.