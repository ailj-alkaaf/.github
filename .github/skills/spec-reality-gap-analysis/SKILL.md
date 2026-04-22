---
name: spec-reality-gap-analysis
description: "Gunakan saat troubleshooting perlu menentukan apakah yang salah itu implementasi, spec, contract, atau requirement yang belum terdefinisi. Skill ini membandingkan spec vs reality, mengklasifikasikan gap, menentukan apakah update spec diperlukan, dan apakah version bump perlu dilakukan. Trigger: spec vs reality, gap analysis, contract outdated, implementation bug, undefined behavior, expected vs actual."
argument-hint: "Berikan spec/contract yang diharapkan, actual behavior yang teramati, dan impact ke consumer."
user-invocable: true
---
# Spec Reality Gap Analysis

Tidak semua bug adalah code bug. Sering kali yang salah adalah spec yang tertinggal, contract yang outdated, atau behavior yang belum pernah didefinisikan dengan benar.

## Kapan Digunakan
- Saat actual behavior tidak cocok dengan spec atau contract
- Saat perlu memutuskan apakah yang harus diperbaiki adalah code, spec, atau keduanya
- Saat ada dugaan contract lama tidak sinkron dengan implementasi saat ini

## Gap Type
- `implementation_bug`
- `spec_incorrect`
- `contract_outdated`
- `undefined_behavior`

## Prosedur

### Langkah 1 — Tangkap Expected vs Actual

```yaml
spec_expected:
  api_response:
    user_id: integer

actual_behavior:
  api_response:
    user_id: string
```

### Langkah 2 — Nyatakan Gap
Tuliskan mismatch yang benar-benar penting untuk consumer.

```yaml
gap_report:
  expected:
    user_id: integer
  actual:
    user_id: string
  impact: "frontend parsing error"
```

### Langkah 3 — Klasifikasikan Gap
- `implementation_bug`: spec benar, code menyimpang
- `spec_incorrect`: sistem reality benar, spec salah
- `contract_outdated`: implementasi/spec berubah tetapi contract belum dibump/disinkronkan
- `undefined_behavior`: requirement belum tegas, perlu klarifikasi

### Langkah 4 — Tentukan Resolution Type

```yaml
resolution_type: fix_implementation | update_spec | update_contract | fix_both | clarify_requirement
```

### Langkah 5 — Turunkan Kebutuhan Update

```yaml
spec_update_required: true | false

update_scope:
  - api contract
  - frontend binding

version_bump:
  required: true | false
  from: v1.2
  to: v1.3
```

## Format Output

```yaml
gap_report:
  expected: {}
  actual: {}
  impact: "..."
  gap_type: implementation_bug | spec_incorrect | contract_outdated | undefined_behavior
  resolution: fix_implementation | update_spec | update_contract | fix_both | clarify_requirement

spec_update_required: true | false

update_scope:
  - ...

version_bump:
  required: true | false
  from: v1.2
  to: v1.3
```

## Guardrail

> ❌ JANGAN: Langsung fix code tanpa cek apakah spec-nya memang benar.
> ✅ LAKUKAN: Selalu bandingkan expected vs actual dulu.

> ❌ JANGAN: Ubah contract tanpa menentukan `gap_type`.
> ✅ LAKUKAN: Tentukan dulu apakah ini bug implementasi, spec yang salah, contract outdated, atau undefined behavior.

> ❌ JANGAN: Biarkan mismatch tersembunyi setelah diagnosis selesai.
> ✅ LAKUKAN: Output `gap_report` selalu wajib.