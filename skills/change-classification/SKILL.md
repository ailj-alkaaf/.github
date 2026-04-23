---
name: change-classification
description: "Gunakan saat perlu mengklasifikasikan perubahan menjadi bugfix, optimization, behavior change, atau breaking change, lalu menentukan dampak ke version bump, layer sync, dan review scope. Trigger: classify change, bugfix severity, behavior change, breaking change, change type, impact classification."
argument-hint: "Berikan change intent yang sudah diklarifikasi, scope perubahan, dan apakah contract ikut berubah."
user-invocable: true
---
# Change Classification

Klasifikasikan perubahan sebelum memutuskan cara eksekusinya. Jenis perubahan menentukan disiplin yang harus diterapkan.

## Kategori

| Type | Dampak Default | Konsekuensi |
|---|---|---|
| `bugfix` | minimal | fokus ke perilaku yang salah, biasanya tanpa contract change |
| `optimization` | medium | evaluasi performa/regresi, behavior idealnya tetap |
| `behavior_change` | tinggi | perlu sinkronisasi downstream dan dokumentasi perubahan |
| `breaking_change` | sangat tinggi | version bump, contract diff, downstream re-sync wajib |

## Prosedur

### Langkah 1 — Cek Sifat Perubahan
- Apakah hanya memperbaiki perilaku yang salah menurut spec? → `bugfix`
- Apakah behavior output tetap sama, hanya cara/performa berubah? → `optimization`
- Apakah user-observable behavior berubah? → `behavior_change`
- Apakah input/output contract, compatibility, atau expectation consumer berubah? → `breaking_change`

### Langkah 2 — Tentukan Kebutuhan Sinkronisasi

```yaml
change_classification:
  type: bugfix | optimization | behavior_change | breaking_change
  impact_level: low | medium | high | critical
  version_bump_required: true | false
  downstream_resync_required: true | false
  review_scope:
    layers: [backend, frontend, api, db, worker]
  reason: "..."
```

### Langkah 3 — Validasi dengan Contract Policy
Jika `type = breaking_change` dan `contract_change_allowed != true` → STOP.

## Guardrail

> ❌ JANGAN: Menyebut perubahan sebagai `bugfix` hanya agar bisa lolos tanpa audit.
> ✅ LAKUKAN: Klasifikasi berdasarkan dampak aktual, bukan niat developer.

> ❌ JANGAN: Lanjut tanpa version bump saat contract berubah secara breaking.
> ✅ LAKUKAN: Gunakan `version-awareness` dan tandai `version_bump_required: true`.