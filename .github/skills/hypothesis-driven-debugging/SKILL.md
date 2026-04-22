---
name: hypothesis-driven-debugging
description: "Gunakan saat perlu troubleshooting secara hypothesis-driven, bukan coba-coba: kumpulkan fakta, bangun system map, bentuk minimal 2-3 hypothesis, timbang evidence yang mendukung dan yang bertentangan, lalu pilih root cause dengan confidence level. Trigger: troubleshoot, root cause, debugging, hypothesis tree, evidence matrix, incident diagnosis, stack trace analysis."
argument-hint: "Berikan symptom/error, logs atau stack trace, langkah reproduksi, waktu kejadian, dan area sistem yang dicurigai."
user-invocable: true
---
# Hypothesis Driven Debugging

Debugging yang disiplin bukan mencari satu tebakan yang terasa benar. Debugging yang disiplin adalah mengeliminasi beberapa kemungkinan sampai tersisa satu penjelasan paling kuat.

## Kapan Digunakan
- Saat perlu mencari root cause dari bug, incident, atau failure
- Saat gejala bisa berasal dari lebih dari satu layer
- Saat developer mulai tergoda untuk patch langsung dari satu log atau satu stack trace

## Prinsip
- **Fakta dulu, interpretasi belakangan**
- **Minimal 2 hypothesis** — idealnya 3 jika sistem cukup kompleks
- **Setiap hypothesis harus punya evidence yang mendukung dan yang bertentangan**
- **Confidence wajib eksplisit** — low | medium | high

## Prosedur

### Langkah 1 — Kumpulkan Fakta
Catat hanya observasi yang bisa diverifikasi:
- symptom
- log / stack trace
- langkah reproduksi
- waktu kejadian
- area sistem yang terlibat

### Langkah 2 — Bangun System Map
Petakan flow end-to-end paling sederhana yang relevan:

```yaml
system_flow:
  - frontend -> api
  - api -> database
  - api -> async worker
```

### Langkah 3 — Bentuk Hypothesis Tree
Minimal dua hypothesis. Jangan berhenti di satu tebakan.

```yaml
hypotheses:
  - id: H1
    cause: "API field mismatch"
  - id: H2
    cause: "DB data invalid"
  - id: H3
    cause: "frontend state bug"
```

### Langkah 4 — Timbang Evidence per Hypothesis
Untuk setiap hypothesis, catat:
- `support`: fakta yang mendukung
- `contradict`: fakta yang melemahkan
- `tests_or_checks`: observasi tambahan yang bisa memvalidasi

```yaml
hypotheses:
  - id: H1
    cause: "API field mismatch"
    support:
      - "response field missing"
    contradict:
      - "DB data valid"
    tests_or_checks:
      - "inspect API response payload"
```

### Langkah 5 — Pilih Root Cause Paling Kuat
Pilih hypothesis yang paling didukung evidence, bukan yang paling mudah di-patch.

```yaml
decision:
  root_cause: "API response mismatch"
  confidence: high
  rejected_hypotheses:
    - H2
    - H3
```

## Format Output

```yaml
issue_summary: "..."

system_flow:
  - frontend -> api
  - api -> database

hypotheses:
  - id: H1
    cause: "..."
    support: []
    contradict: []
    status: strongest | plausible | rejected

root_cause: "..."
confidence: low | medium | high
```

## Guardrail

> ❌ JANGAN: Menyimpulkan root cause dari satu log saja.
> ✅ LAKUKAN: Bangun minimal dua hypothesis dan timbang evidence.

> ❌ JANGAN: Langsung menulis recommended fix sebelum root cause cukup kuat.
> ✅ LAKUKAN: Putuskan root cause dulu, baru lanjut ke handoff/recommendation.

> ❌ JANGAN: Menyamakan suspicion dengan evidence.
> ✅ LAKUKAN: Pisahkan `support`, `contradict`, dan `tests_or_checks`.