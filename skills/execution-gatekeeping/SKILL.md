---
name: execution-gatekeeping
description: "Gunakan saat orchestrator atau scheduler perlu menentukan apakah sebuah task boleh dijalankan, harus diblok, atau invalid. Fokus pada contract readiness, version match, dependency completion, scope validity, dan authority to STOP. Trigger: gatekeeping, ready check, blocked task, invalid task, contract readiness, dependency complete, execution authority."
argument-hint: "Berikan task, dependency status, contract references, dan scope/boundary task yang akan dievaluasi."
user-invocable: true
---
# Execution Gatekeeping

Task tidak boleh jalan hanya karena ada slot eksekusi. Task boleh jalan hanya jika semua gate lulus. Scheduler yang tidak berani STOP adalah sumber crash.

## Kapan Digunakan
- Sebelum task dipindah dari `pending`/`blocked` ke `ready`
- Saat orchestrator harus memutuskan `ready | blocked | invalid`
- Saat perlu memverifikasi contract version, dependency completion, dan scope clarity

## Gate yang Wajib Dicek

### 1. Contract Gate
- Semua contract/file di `consumes` tersedia
- Versi exact match
- Tidak ada `[OPEN]`, `[TODO]`, atau ambiguity

### 2. Dependency Gate
- Semua prerequisite state = `done`
- Tidak ada dependency yang `failed` tanpa recovery decision

### 3. Scope Gate
- Input jelas
- Output jelas
- Boundary `modifies` jelas
- Owner task jelas

### 4. Conflict Gate
- Tidak ada active task lain yang menulis scope yang sama
- Tidak ada producer lain yang mencoba menghasilkan contract yang sama

## Status Decision

```text
Semua gate lulus? 
├── Ya → ready
└── Tidak
    ├── dependency/contract belum siap → blocked
    └── scope rusak / conflict struktural / cycle → invalid
```

## Format Output

```yaml
gate_result:
  task: frontend-ui
  status: blocked
  checks:
    contract_gate: pass | fail
    dependency_gate: pass | fail
    scope_gate: pass | fail
    conflict_gate: pass | fail
  blockers:
    - "ui.checkout.v1.0 not found"
    - "api-implement still running"
  next_action: "wait | escalate | reject"
```

## Guardrail

> ❌ JANGAN: Ubah `blocked` jadi `ready` karena merasa dependency "hampir selesai".
> ✅ LAKUKAN: Hanya `done` yang membuka gate.

> ❌ JANGAN: Tandai task `blocked` jika sebenarnya definisinya rusak.
> ✅ LAKUKAN: Gunakan `invalid` untuk graph atau task yang secara struktur tidak valid.

> ❌ JANGAN: Lanjutkan task yang mengonsumsi contract versi berbeda.
> ✅ LAKUKAN: Block atau invalid sesuai tingkat masalahnya.