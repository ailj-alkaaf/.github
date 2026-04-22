---
name: async-ui-strategy
description: "Gunakan saat perlu menentukan strategi async untuk UI: loading states per resource, retry policy, optimistic UI, request deduplication, dan stale data handling. Trigger: loading state, optimistic UI, retry UI, dedupe request, stale data, cancel in-flight, skeleton loading."
argument-hint: "Berikan daftar resource yang perlu di-fetch dan NFR latency dari interface contract. Skill ini menentukan strategi per resource."
user-invocable: true
---
# Async UI Strategy

Tentukan strategi async per resource — bukan global. Setiap resource punya karakteristik yang berbeda: ada yang butuh optimistic UI, ada yang butuh retry, ada yang butuh cancel in-flight.

## Kapan Digunakan
- Saat menentukan loading indicator yang tepat per resource
- Saat memutuskan apakah perlu optimistic UI
- Saat mendefinisikan retry behavior dari sisi UI
- Saat mencegah race condition dari concurrent requests

## Decision Tree per Resource

### 1. Loading Indicator
```
Berapa lama estimasi operasi ini?
├── < 300ms → tidak perlu loading indicator (terlalu cepat)
├── 300ms - 1000ms → spinner atau subtle indicator
├── 1000ms - 3000ms → skeleton loading (lebih baik dari spinner untuk data)
└── > 3000ms → progress indicator + pesan "sedang memproses..."
    Pertimbangkan: apakah ini harusnya async dengan webhook/event?
```

### 2. Optimistic UI
```
Apakah operasi ini bisa di-optimistic?
├── Operasi yang hampir pasti berhasil (like, bookmark, toggle preference)
│   → ✅ Optimistic UI dengan rollback jika error
├── Operasi yang bisa gagal karena business rule (bayar, order)
│   → ❌ Tidak optimistic — tunggu konfirmasi server
└── Operasi yang butuh ID dari server (create new resource)
    → ❌ Tidak optimistic — atau gunakan temp ID dengan reconciliation
```

**Jika optimistic UI digunakan, wajib tentukan rollback strategy:**
```yaml
optimistic_ui:
  enabled: true
  strategy: |
    1. Update state lokal segera saat user action
    2. Simpan snapshot state sebelum update
    3. Kirim request ke server
    4. Jika success: confirm (update state dengan data server)
    5. Jika error: rollback ke snapshot + tampilkan error
  rollback_message: "<pesan yang ditampilkan ke user saat rollback>"
```

### 3. Retry Policy
```
Apakah error bersifat transient (timeout, network)?
├── Ya → retry dengan exponential backoff
│   Berapa kali?
│   ├── Operasi baca (GET): 3x retry transparan (tanpa notif ke user)
│   └── Operasi tulis (POST/PATCH): 2x retry → jika gagal, tunjukkan ke user
└── Tidak (business error: 400, 403, 404, 409) → tidak retry, langsung error state
```

```yaml
retry:
  enabled: true
  max_attempts: 3
  backoff: exponential
  initial_delay_ms: 1000
  max_delay_ms: 10000
  retry_on:            # hanya error transient
    - network_timeout
    - server_error_5xx
  no_retry_on:         # error bisnis — tidak perlu retry
    - validation_error_4xx
    - not_found_404
    - forbidden_403
    - conflict_409
  show_retry_to_user: <true|false>    # apakah user tahu sedang retry?
```

### 4. Request Deduplication
```
Apakah user bisa trigger operasi yang sama berkali-kali?
├── Ya, operasi baca (GET yang sama dalam waktu singkat)
│   → dedupe: ignore duplicate atau cancel in-flight
├── Ya, operasi tulis (form submit ganda)
│   → dedupe: guard di state machine (bukan di network layer)
└── Tidak → tidak perlu dedupe
```

```yaml
dedupe:
  enabled: true
  strategy: cancel_in_flight    # cancel request lama saat ada request baru
  # atau:
  strategy: ignore_duplicate    # abaikan request baru jika ada yang in-flight
  window_ms: 500                # debounce window (misal untuk search)
```

### 5. Stale Data Handling
```
Apakah data ini bisa stale saat user kembali ke halaman?
├── Data real-time (harga, stok, status order) → refetch on focus
├── Data semi-static (profil user, setting) → stale-while-revalidate
└── Data static (daftar negara, kategori) → cache agresif, jarang refetch
```

```yaml
stale_data:
  strategy: refetch_on_focus         # refetch saat window/tab di-focus kembali
  # atau:
  strategy: stale_while_revalidate   # tampilkan data lama, fetch baru di background
  # atau:
  strategy: manual                   # user trigger refetch secara eksplisit
  stale_time_ms: 60000               # berapa lama data dianggap segar
  cache_time_ms: 300000              # berapa lama data disimpan di cache setelah tidak dipakai
```

## Format Output per Resource

```yaml
async_strategy:
  <resource_name>:
    initial_fetch: on_mount | on_demand | on_event
    loading_indicator: skeleton | spinner | progress | none
    empty_state: "<pesan atau komponen hint saat data kosong>"

    retry:
      enabled: true | false
      max_attempts: N
      backoff: exponential | fixed
      initial_delay_ms: N
      retry_on: [network_timeout, server_error_5xx]
      no_retry_on: [validation_error_4xx, not_found_404]
      show_retry_to_user: true | false

    optimistic_ui:
      enabled: true | false
      strategy: "<deskripsi strategi jika enabled>"
      rollback_message: "<pesan ke user saat rollback>"
      note: "<alasan dipilih atau tidak dipilih>"

    dedupe:
      enabled: true | false
      strategy: cancel_in_flight | ignore_duplicate | debounce
      window_ms: N   # jika debounce

    stale_data:
      strategy: refetch_on_focus | stale_while_revalidate | manual | none
      stale_time_ms: N
      cache_time_ms: N
```

## Anti-pattern yang Harus Dihindari

| Anti-pattern | Masalah | Solusi |
|---|---|---|
| Single global `isLoading` | Tidak bisa tahu operasi mana yang loading | Loading per resource |
| Retry semua error termasuk 4xx | Retry validation error tidak berguna, bikin lambat | Retry hanya 5xx dan timeout |
| Optimistic UI tanpa rollback | Jika error, UI dan data tidak konsisten | Selalu definisikan rollback strategy |
| Tidak ada stale handling | User lihat data lama tanpa tahu | Tentukan strategy per tipe data |
| Cancel in-flight tanpa notification | User tidak tahu request sebelumnya dibatalkan | Pastikan state konsisten setelah cancel |

## Guardrail

> ❌ JANGAN: Set `optimistic_ui: true` untuk operasi finansial atau operasi yang tidak bisa di-rollback.
> ✅ LAKUKAN: Optimistic UI hanya untuk operasi yang side effect-nya reversible dan hampir pasti berhasil.

> ❌ JANGAN: Retry tanpa batas atau dengan delay yang terlalu pendek.
> ✅ LAKUKAN: Max attempts + exponential backoff — mencegah thundering herd ke server.

> ❌ JANGAN: Abaikan empty state — biarkan tampilan kosong tanpa penjelasan.
> ✅ LAKUKAN: Setiap resource yang bisa kosong harus punya `empty_state` yang terdefinisi.
