---
name: failure-recovery-supervision
description: "Gunakan saat scheduler atau orchestrator perlu menangani task failed: memilih retry, halt, atau escalate; mempropagasikan dampak kegagalan ke downstream; dan menjaga state task tetap konsisten. Trigger: recovery mode, failed task, retry policy, halt execution, failure propagation, supervisor, task state management."
argument-hint: "Berikan task state saat ini, jenis kegagalan, dependency graph, dan policy retry/halt yang berlaku."
user-invocable: true
---
# Failure Recovery Supervision

Saat satu task gagal, sistem tidak boleh panik dan tidak boleh pura-pura aman. Supervisi recovery menentukan apakah sistem retry, pause, atau berhenti total.

## Kapan Digunakan
- Saat ada task `failed`
- Saat orchestrator masuk mode Recovery
- Saat perlu mempropagasikan dampak failure ke task downstream

## State Model

```yaml
states:
  - pending
  - ready
  - running
  - blocked
  - failed
  - done
```

## Klasifikasi Failure
- **Transient**: timeout, flaky network, temporary lock → boleh pertimbangkan retry
- **Deterministic**: contract missing, version mismatch, conflict, validation fail → retry tidak berguna
- **Structural**: cycle, duplicate owner, overlapping write scope tanpa aturan → halt dan escalate

## Prosedur

### Langkah 1 — Klasifikasikan Failure
Tentukan failure type lebih dulu. Jangan retry sebelum tahu ini transient atau deterministic.

### Langkah 2 — Putuskan Recovery Action

```text
Failure transient?
├── Ya → retry terbatas dengan count eksplisit
└── Tidak
    ├── deterministic → halt task + block downstream
    └── structural → halt system branch + escalate
```

### Langkah 3 — Propagasi State
- Jika task `failed`, semua downstream yang bergantung langsung padanya menjadi `blocked`
- Jika failure `structural`, semua task di branch terkait masuk `blocked` atau `invalid`
- Jangan ubah task lain yang benar-benar independen

### Langkah 4 — Catat Recovery Decision
Setiap keputusan recovery harus eksplisit:

```yaml
recovery_action:
  task: api-implement
  failure_type: transient
  action: retry
  retry_attempt: 1
  max_retries: 2
  downstream_effect:
    - frontend-ui: blocked
```

## Format Output

```yaml
recovery_status:
  mode: planning | execution | recovery
  failed_tasks:
    - id: api-implement
      failure_type: deterministic
      action: halt
      reason: "db contract version mismatch"
  propagated_blockers:
    - task: frontend-ui
      blocked_by: api-implement
  escalation_required: true | false
```

## Guardrail

> ❌ JANGAN: Retry error yang jelas-jelas deterministic.
> ✅ LAKUKAN: Retry hanya untuk failure transient dengan batas eksplisit.

> ❌ JANGAN: Biarkan downstream tetap `ready` setelah dependency `failed`.
> ✅ LAKUKAN: Propagasikan blocker secara eksplisit.

> ❌ JANGAN: Hentikan seluruh sistem jika failure hanya terjadi di satu branch independen.
> ✅ LAKUKAN: Isolasi blast radius sesuai graph.