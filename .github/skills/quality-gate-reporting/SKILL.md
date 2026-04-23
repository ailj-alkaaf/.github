---
name: quality-gate-reporting
description: "Gunakan saat perlu menghasilkan final verdict kualitas sistem setelah test suite selesai: klasifikasi severity temuan, coverage map, pass criteria, dan verdict READY/NOT READY/CONDITIONAL. Trigger: quality gate, final verdict, qa report, release readiness, test coverage map, blocker classification, severity."
argument-hint: "Berikan hasil eksekusi test suite per layer (pass/fail/skipped per test case) dan test_definition dari backend-system + frontend-system sebagai target coverage."
user-invocable: true
---
# Quality Gate Reporting

Verdict kualitas bukan sekedar "pass atau fail" — ia harus mengklasifikasikan temuan, memetakan coverage, dan memberi keputusan yang bisa langsung dieksekusi.

## Kapan Digunakan
- Setelah seluruh test suite selesai dijalankan
- Saat perlu menentukan apakah sistem siap di-release
- Saat perlu melaporkan temuan ke orchestrator untuk update task state
- Saat perlu menetapkan blocker vs non-blocker

## Klasifikasi Severity Temuan

```yaml
severity_levels:
  blocker:
    definition: "System tidak bisa berfungsi untuk use case utama"
    examples:
      - Migration gagal dijalankan
      - Critical path e2e fail (login, checkout, core feature)
      - Contract mismatch antara service di runtime
      - Data corruption atau data loss
    verdict_impact: NOT READY — tidak boleh release

  critical:
    definition: "Fitur utama rusak tapi ada workaround"
    examples:
      - Integration test fail di happy path utama
      - Error handling tidak sesuai contract
      - Async consumer tidak proses semua message
    verdict_impact: NOT READY — kecuali ada explicit exception dari stakeholder

  major:
    definition: "Fitur non-core rusak atau behavior tidak sesuai spec"
    examples:
      - Edge case tidak ditangani
      - Performa di luar NFR tapi masih bisa dipakai
      - UI state tidak konsisten di kondisi tertentu
    verdict_impact: CONDITIONAL — bisa release dengan catatan

  minor:
    definition: "Tidak mempengaruhi fungsi, estetika atau typo"
    examples:
      - Label salah
      - Pesan error kurang informatif
      - Warning di console yang tidak mempengaruhi behavior
    verdict_impact: READY — catat sebagai known issue
```

## Coverage Map

Bandingkan `test_definition` (planned) vs test yang benar-benar dijalankan (actual):

```yaml
coverage_map:
  backend:
    unit_tests:
      planned: N
      executed: N
      pass: N
      fail: N
      skipped: N
      coverage_pct: N%
    integration_tests:
      planned: N
      executed: N
      pass: N
      fail: N
      skipped: N
      coverage_pct: N%
    contract_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
    e2e_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
    regression_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
    async_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
    migration_compatibility_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
  frontend:
    unit_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
    component_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
    integration_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
    e2e_tests: { planned: N, executed: N, pass: N, fail: N, coverage_pct: N% }
```

## Pass Criteria

```yaml
pass_criteria:
  minimum_coverage:
    unit_tests: 80%           # di bawah ini = NOT READY
    integration_tests: 70%
    e2e_tests: 100%           # semua planned e2e harus dijalankan
    migration_tests: 100%     # tidak boleh ada yang skip
  
  zero_tolerance:             # temuan ini langsung NOT READY meski satu pun ada:
    - severity: blocker
    - migration_fail: any
    - contract_mismatch: any
    - critical_path_e2e: fail
```

## Format Verdict

```yaml
qa_report:
  feature: <nama-fitur>
  executed_at: YYYY-MM-DD HH:MM TZ
  environment: staging | ci

  verdict: READY | NOT READY | CONDITIONAL
  # READY        — semua pass criteria terpenuhi, tidak ada blocker/critical
  # NOT READY    — ada blocker atau critical yang belum diselesaikan
  # CONDITIONAL  — ada major/minor, bisa release dengan catatan eksplisit

  summary:
    total_tests: N
    pass: N
    fail: N
    skipped: N
    flaky: N

  findings:
    - id: QA-001
      severity: blocker | critical | major | minor
      layer: unit | integration | contract | e2e | regression | async | migration | component
      test_name: "<nama test>"
      description: "<apa yang gagal>"
      expected: "<behavior yang diharapkan>"
      actual: "<behavior yang terjadi>"
      owner: Backend Implementor | Frontend Implementor
      action_required: fix | investigate | accept

  coverage_map: <lihat format di atas>

  conditions:              # isi hanya jika verdict = CONDITIONAL
    - "<kondisi yang harus dipenuhi sebelum atau sesudah release>"

  release_notes:           # known issues yang diterima
    - "<minor issue yang tidak memblokir>"
```

## Propagasi ke Orchestrator

Setelah verdict ditentukan:

```yaml
orchestrator_update:
  task_id: qa.<fitur>
  status: done | failed
  # done   → jika READY atau CONDITIONAL (dengan conditions terdokumentasi)
  # failed → jika NOT READY

  blocked_tasks: []     # task implementor yang perlu diretrigger berdasarkan findings
  findings_ref: docs/product/<fitur>/qa-report.md
```

## Guardrail

> ❌ JANGAN: Berikan verdict READY jika ada satu pun temuan `blocker`.
> ✅ LAKUKAN: `blocker` = NOT READY, tanpa exception.

> ❌ JANGAN: Skip test yang tidak bisa dijalankan tanpa mencatatnya.
> ✅ LAKUKAN: Setiap skip harus punya alasan eksplisit di report.

> ❌ JANGAN: Gabung verdict dengan rekomendasi fix — QA hanya melaporkan, bukan memperbaiki.
> ✅ LAKUKAN: `action_required: fix` + `owner` yang jelas — serahkan ke implementor.

> ❌ JANGAN: Tulis coverage sebagai narasi tanpa angka.
> ✅ LAKUKAN: Semua coverage dalam persentase yang bisa diverifikasi.
