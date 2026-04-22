---
name: change-intent-clarification
description: "Gunakan sebelum melakukan hotfix, patch, atau surgical change untuk memaksa klarifikasi intent perubahan: bug atau expected behavior, tujuan perubahan, backward compatibility, constraint, dan apakah contract boleh berubah. Trigger: hotfix intake, change intent, bug or feature, backward compatibility, contract change allowed, clarify before patch."
argument-hint: "Berikan deskripsi masalah/perubahan, behavior saat ini, outcome yang diinginkan, dan constraint yang sudah diketahui."
user-invocable: true
---
# Change Intent Clarification

Jangan patch code dulu. Paksa intent perubahan menjadi eksplisit sebelum satu baris kode diubah.

## Kapan Digunakan
- Sebelum hotfix, patch cepat, atau surgical change
- Saat perubahan tampak kecil tetapi bisa memengaruhi behavior lintas layer
- Saat belum jelas apakah kasus ini bug, optimization, atau behavior change

## Pertanyaan Wajib

```text
1. Ini bug fix atau expected behavior change?
2. Tujuan perubahan apa yang ingin dicapai?
3. Ada constraint khusus? (deadline, scope file, zero downtime, no schema change, dll)
4. Apakah backward compatibility penting?
5. Apakah perubahan ini boleh mengubah contract?
6. Apakah ada batas rollback atau area yang tidak boleh disentuh?
```

## Prosedur

### Langkah 1 — Kumpulkan Fakta Minimum
Wajib dapatkan:
- behavior saat ini
- behavior yang diharapkan
- constraint yang eksplisit
- izin untuk contract change: `yes | no`

### Langkah 2 — Deteksi Ambiguitas
Jika intent masih kabur, jangan lanjut ke analisis teknis.

### Langkah 3 — Hasilkan Change Intent

```yaml
change_intent:
  type: bugfix | optimization | behavior_change | unknown
  current_behavior: "..."
  expected_behavior: "..."
  constraints:
    - "..."
  backward_compatibility: required | optional | not_required | unknown
  contract_change_allowed: true | false | unknown
  rollback_constraint: "..."
  status: confirmed | needs_clarification
```

## Guardrail

> ❌ JANGAN: Mulai edit code saat `status = needs_clarification`.
> ✅ LAKUKAN: Stop dan minta jawaban untuk pertanyaan wajib.

> ❌ JANGAN: Asumsikan contract change boleh hanya karena patch terlihat kecil.
> ✅ LAKUKAN: Minta izin eksplisit.