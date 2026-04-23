---
name: test-driven-backend-design
description: "Gunakan saat perlu mendefinisikan test case backend sebelum code ditulis: unit, integration, contract, validation, dan async behavior berdasarkan spec serta contract. Trigger: test-first backend, backend test design, contract-based tests, define tests before code, backend test cases."
argument-hint: "Berikan contract, expected behavior, error cases, dan async flow yang perlu diuji."
user-invocable: true
---
# Test Driven Backend Design

Implementor backend tidak boleh mengarang behavior. Kunci perilaku lewat test definition sebelum kode ada.

## Kapan Digunakan
- Saat backend blueprint sedang disusun
- Saat API dan async behavior perlu dikunci sebelum implementasi
- Saat QA dan implementor perlu target perilaku yang sama

## Jenis Test yang Wajib Dipertimbangkan
- unit test
- integration test
- contract test
- validation/error test
- async processing test

## Prosedur

### Langkah 1 — Ambil Behavior dari Contract
Untuk tiap endpoint, job, worker, atau handler:
- input valid
- input invalid
- error dependency
- conflict state
- async retry / duplicate execution bila relevan

### Langkah 2 — Susun Test Cases Sebelum Kode

```yaml
test_cases:
  - name: login success
    level: integration
    input: valid credentials
    expected: 200 OK
```

### Langkah 3 — Kelompokkan per Owner
- service tests
- handler tests
- worker tests

## Format Output

```yaml
test_definition:
  contract_tests: []
  unit_tests: []
  integration_tests: []
  async_tests: []
```

## Guardrail

> ❌ JANGAN: Menunda test definition sampai implementasi selesai.
> ✅ LAKUKAN: Behavior dikunci dulu, code mengikuti.

> ❌ JANGAN: Hanya definisikan happy path.
> ✅ LAKUKAN: Error path dan edge case wajib ada.