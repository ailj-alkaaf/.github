---
name: regression-awareness
description: "Gunakan saat perlu mengidentifikasi flow yang berpotensi rusak setelah patch, menyusun recommended tests, dan menentukan rollback trigger. Trigger: regression risk, what could break, impacted tests, smoke tests after fix, retest scope, rollback trigger."
argument-hint: "Berikan blast radius, classification perubahan, dan area code/flow yang disentuh."
user-invocable: true
---
# Regression Awareness

Setelah patch, pertanyaan utamanya bukan 'berhasil diperbaiki?' tapi 'apa lagi yang mungkin ikut rusak?'

## Kapan Digunakan
- Sebelum dan sesudah hotfix diterapkan
- Saat perlu menentukan test yang harus diulang
- Saat perlu menentukan kapan perubahan harus di-rollback

## Prosedur

### Langkah 1 — Turunkan Flow Berisiko
Ambil dari blast radius semua flow yang memakai artifact yang sama.

### Langkah 2 — Rekomendasikan Test
Buat daftar test minimal:
- happy path terkait bug/perubahan
- failure path yang relevan
- smoke path untuk consumer utama

### Langkah 3 — Tentukan Rollback Trigger
Definisikan kondisi yang berarti patch harus dibatalkan.

```yaml
regression_risk:
  flows:
    - login flow
    - session validation
  risk: low | medium | high | critical
  recommended_tests:
    - login success
    - invalid credential
    - session refresh
  rollback_triggers:
    - authentication failure rate meningkat
    - session invalidation tidak sesuai expected behavior
```

## Guardrail

> ❌ JANGAN: Hanya jalankan test pada baris yang diubah.
> ✅ LAKUKAN: Ulangi test pada flow yang mengonsumsi output yang sama.

> ❌ JANGAN: Selesaikan hotfix tanpa rollback trigger.
> ✅ LAKUKAN: Tentukan kapan patch dianggap harus ditarik.