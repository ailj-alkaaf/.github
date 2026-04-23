---
name: test-execution-strategy
description: "Gunakan saat perlu menentukan urutan eksekusi test suite, setup/teardown environment, isolasi test data, kebijakan flaky test, dan kapan abort vs lanjut meski ada failure. Trigger: jalankan test suite, test order, test environment, seed data, flaky test, abort strategy, test isolation, test runner."
argument-hint: "Berikan daftar layer test yang akan dijalankan, framework yang dipakai, dan apakah ada dependency antar layer."
user-invocable: true
---
# Test Execution Strategy

Menulis test tidak cukup — cara menjalankannya menentukan apakah hasilnya bisa dipercaya.

## Kapan Digunakan
- Saat QA Agent menyusun rencana eksekusi test suite
- Saat perlu menentukan urutan layer test yang aman
- Saat perlu mendefinisikan kebijakan flaky test dan abort
- Saat perlu memastikan test berjalan dalam isolasi yang benar

## Urutan Eksekusi yang Benar

Layer test harus dijalankan berurutan — tidak boleh loncat atau paralel antar layer:

```
1. migration_compatibility_tests  ← schema valid, rollback bersih
2. unit_tests                     ← logika terisolasi, tanpa dependency
3. contract_tests                 ← shape request/response sesuai contract
4. component_tests (frontend)     ← render per state, tanpa API nyata
5. integration_tests              ← cross-service, DB nyata, queue nyata
6. async_tests                    ← worker, cron, event consumer
7. e2e_tests                      ← real browser / real API dari entry user
8. regression_tests               ← flow yang pernah rusak, wajib tetap pass
```

Jika layer N gagal — **jangan lanjut ke layer N+1**. Failure di layer bawah membuat layer atas tidak reliable.

## Test Environment

### Setup
- Gunakan environment terpisah dari production (staging / test / ci)
- Database harus fresh atau di-reset sebelum suite dimulai
- Seed data harus deterministik — hasilnya sama setiap kali
- External service wajib di-mock kecuali layer integration/e2e yang membutuhkan real service

### Teardown
- Hapus semua data test setelah suite selesai
- Rollback migration test jika layer migration gagal di tengah
- Pastikan port, connection, dan resource dilepas

### Isolasi
- Setiap test case tidak boleh bergantung pada state test lain
- Urutan eksekusi dalam satu layer harus bisa diacak tanpa mengubah hasil
- Jika ada shared state — itu bug test, bukan fitur

## Kebijakan Flaky Test

```yaml
flaky_test_policy:
  max_retry: 2          # coba ulang maksimal 2x sebelum dianggap fail
  retry_delay_ms: 500   # jeda antar retry
  mark_as: flaky        # tandai di report, bukan langsung fail
  threshold:            # jika > N test flaky dalam satu layer:
    count: 3
    action: abort_layer # hentikan layer, eskalasi ke QA lead
```

Flaky test adalah sinyal — jangan di-suppress, jangan di-ignore.

## Abort Strategy

```yaml
abort_policy:
  # Abort seluruh suite jika:
  abort_all_if:
    - migration_compatibility_tests: any_fail   # schema rusak = tidak ada gunanya lanjut
    - unit_tests: fail_rate > 20%               # fundamental logic broken
  
  # Abort layer saat ini dan skip ke report jika:
  abort_layer_if:
    - integration_tests: fail_rate > 50%        # sistem tidak stabil
    - e2e_tests: critical_path_fail             # user journey utama rusak
  
  # Tetap lanjut tapi catat sebagai warning:
  continue_with_warning_if:
    - any_layer: isolated_edge_case_fail
    - regression_tests: non_critical_fail
```

## Format Output

```yaml
execution_plan:
  environment: test | staging | ci
  seed_strategy: fresh | incremental
  layers:
    - name: migration_compatibility_tests
      runner: <framework>
      parallel: false
      timeout_seconds: 60
      on_fail: abort_all
    - name: unit_tests
      runner: <framework>
      parallel: true
      timeout_seconds: 120
      on_fail: abort_layer_if_rate > 20%
    - name: integration_tests
      runner: <framework>
      parallel: false
      timeout_seconds: 300
      on_fail: abort_layer_if_rate > 50%
    - name: e2e_tests
      runner: <framework>
      parallel: false
      timeout_seconds: 600
      on_fail: abort_layer_if_critical_path
  flaky_policy:
    max_retry: 2
    retry_delay_ms: 500
```

## Guardrail

> ❌ JANGAN: Jalankan e2e sebelum unit dan integration pass.
> ✅ LAKUKAN: Ikuti urutan layer — failure bawah = stop, jangan lanjut.

> ❌ JANGAN: Biarkan test berbagi state atau data antar test case.
> ✅ LAKUKAN: Setiap test case harus bisa berdiri sendiri.

> ❌ JANGAN: Suppress atau skip flaky test tanpa mencatatnya.
> ✅ LAKUKAN: Tandai flaky, retry, laporkan — jangan sembunyi.

> ❌ JANGAN: Jalankan test tanpa teardown — resource leak merusak run berikutnya.
> ✅ LAKUKAN: Selalu cleanup setelah suite selesai, bahkan jika abort.
