---
name: contract-diffing
description: "Gunakan saat perubahan menyentuh API, DB, event, atau UI contract dan perlu dijelaskan apa yang berubah, apakah breaking, dan consumer mana yang harus disinkronkan. Trigger: contract diff, before after contract, schema diff, breaking change analysis, response shape change, field diff."
argument-hint: "Berikan contract sebelum dan sesudah, atau deskripsi field/shape yang berubah."
user-invocable: true
---
# Contract Diffing

Jangan tulis 'contract diupdate' tanpa menjelaskan diff-nya. Downstream butuh before/after yang eksplisit.

## Kapan Digunakan
- Saat input/output shape berubah
- Saat field, tipe, optionality, atau semantics contract berubah
- Saat perlu menentukan apakah perubahan breaking

## Prosedur

### Langkah 1 — Tangkap Before dan After
Ambil hanya bagian yang benar-benar berubah.

### Langkah 2 — Klasifikasikan Perubahan
- tambah field opsional → biasanya non-breaking
- ubah tipe field → breaking
- hapus field → breaking
- ubah semantics/meaning → treat as breaking jika consumer bisa salah interpretasi

### Langkah 3 — Hasilkan Diff

```yaml
contract_diff:
  contract_ref: api.auth-service.login.v1.0
  before:
    user_id: integer
  after:
    user_id: string
  breaking: true
  downstream_sync_required: true
  affected_consumers:
    - frontend login page
    - session validator
```

Jika tidak ada perubahan contract:

```yaml
contract_diff:
  contract_ref: api.auth-service.login.v1.0
  changed: false
  breaking: false
```

## Guardrail

> ❌ JANGAN: Menyembunyikan contract change di bawah label "minor cleanup".
> ✅ LAKUKAN: Semua diff harus eksplisit.

> ❌ JANGAN: Ubah contract file tanpa diff dan changelog.
> ✅ LAKUKAN: Diff, breaking status, dan downstream sync wajib ada.