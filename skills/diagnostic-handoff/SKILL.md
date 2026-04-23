---
name: diagnostic-handoff
description: "Gunakan setelah root cause dan gap type diketahui untuk menentukan recommended actions, required updates, dan handoff ke agent yang tepat tanpa melakukan fix langsung. Trigger: diagnostic handoff, recommended fix, handoff_to, resolution routing, update scope, notify dependent agents."
argument-hint: "Berikan root cause, confidence, gap_report, blast radius, dan constraint perubahan."
user-invocable: true
---
# Diagnostic Handoff

Troubleshooter berhenti di diagnosis yang kuat. Setelah itu, ia harus menyerahkan pekerjaan ke agent yang tepat dengan rekomendasi yang cukup spesifik, tanpa ikut memperbaiki.

## Kapan Digunakan
- Setelah root cause paling mungkin sudah dipilih
- Saat perlu memutuskan apakah next step adalah fix code, update spec, update contract, atau klarifikasi requirement
- Saat perlu memberi handoff yang jelas ke agent downstream

## Routing Rule

| Gap / Resolution | Handoff Utama |
|---|---|
| `implementation_bug` + `fix_implementation` | `Hotfix Implementor` |
| `implementation_bug` + `fix_both` | `Hotfix Implementor` + `Interface Contract` |
| `spec_incorrect` + `update_spec` | `System Architect` atau `Product Strategist` |
| `contract_outdated` + `update_contract` | `Interface Contract` |
| `undefined_behavior` + `clarify_requirement` | `Product Strategist - Clarify` atau `System Architect - Clarify` |
| Multi-layer sync setelah perubahan | `Technical Orchestrator` |

## Prosedur

### Langkah 1 — Turunkan Recommended Actions
Tuliskan tindakan spesifik, bukan umum.

```yaml
recommended_actions:
  - "align API response with contract"
  - "validate response schema before returning payload"
```

### Langkah 2 — Tentukan Handoff
Pilih agent berdasarkan `resolution_type`, bukan berdasarkan siapa yang paling dekat.

### Langkah 3 — Tentukan Required Updates

```yaml
required_updates:
  - api contract v1.2 -> v1.3
  - frontend binding update
  - documentation update
```

### Langkah 4 — Sertakan Risiko Lanjutan
Jika diagnosis benar tetapi implementasi salah dilakukan, area mana yang berpotensi regress?

### Langkah 5 — Susun Handoff Package untuk Hotfix Implementor
Jika handoff menuju `Hotfix Implementor`, paket minimal yang harus ikut dibawa adalah:

```yaml
troubleshooting_handoff:
  issue_summary: "..."
  root_cause: "..."
  confidence: medium | high
  gap_report: {}
  blast_radius: {}
  recommended_actions: []
  required_updates: []
  risk: []
  constraints_for_hotfix: []
```

Jika `confidence = low`, jangan handoff ke Hotfix Implementor dulu.

## Format Output

```yaml
recommended_actions:
  - "..."

required_updates:
  - "..."

handoff_to:
  - Hotfix Implementor

risk:
  - "potential regression in login flow"

troubleshooting_handoff:
  issue_summary: "..."
  root_cause: "..."
  confidence: medium | high
  gap_report: {}
  blast_radius: {}
  recommended_actions: []
  required_updates: []
  risk: []
  constraints_for_hotfix: []
```

## Guardrail

> ❌ JANGAN: Menulis code fix di bagian handoff.
> ✅ LAKUKAN: Berikan arah perubahan, area, dan owner berikutnya.

> ❌ JANGAN: Handoff tanpa menjelaskan kenapa agent itu yang harus menerima.
> ✅ LAKUKAN: Pastikan `resolution_type` konsisten dengan agent tujuan.

> ❌ JANGAN: Handoff ke `Hotfix Implementor` saat diagnosis masih lemah.
> ✅ LAKUKAN: Hanya handoff jika root cause cukup kuat dan confidence minimal `medium`.