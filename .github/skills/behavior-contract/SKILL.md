---
name: behavior-contract
description: "Gunakan saat perlu mendefinisikan behavior komunikasi: idempotency, retry policy, ordering, timeout, error handling, dan DLQ. Berlaku untuk sync maupun async interface. Trigger: idempotent, retry, DLQ, ordering, timeout, backpressure, behavior contract."
argument-hint: "Gunakan setelah interface type (sync/async) dan payload schema ditentukan, untuk melengkapi behavior specification."
user-invocable: true
---
# Behavior Contract

Definisikan bagaimana interface berperilaku di kondisi normal dan tidak normal. Contract tanpa behavior specification adalah contract yang tidak lengkap.

## Kapan Digunakan
- Setelah payload schema didefinisikan
- Saat menentukan apakah interface harus idempotent
- Saat mendefinisikan retry policy dan DLQ
- Saat menentukan timeout dan ordering requirement

## Aspek Behavior yang Harus Didefinisikan

### 1. Idempotency

**Kapan interface harus idempotent?**

| Kondisi | Idempotent? |
|---------|-------------|
| Operasi bisa terjadi lebih dari sekali karena retry | ✅ Wajib |
| Async dengan delivery guarantee `at_least_once` | ✅ Wajib untuk consumer |
| Operasi baca (GET) | ✅ Naturally idempotent |
| Operasi yang side effect-nya bisa diulang (kirim email berulang kali) | ✅ Harus idempotent |
| Create yang dipanggil sekali saja, no retry | ❌ Tidak perlu |

**Cara mendefinisikan idempotency key:**

```yaml
# Untuk sync (REST)
behavior:
  idempotent: true
  idempotency_key:
    source: header          # atau: field, path_param
    header_name: X-Idempotency-Key
    type: uuid
    description: "Client-generated UUID unik per request. Jika request dengan key yang sama diterima ulang dalam 24 jam, kembalikan response yang sama tanpa memproses ulang."
    ttl_hours: 24

# Untuk async (event consumer)
behavior:
  idempotent_consumer: true
  idempotency_key:
    field: order_id         # field di payload yang digunakan sebagai key
    description: "Consumer harus cek apakah order_id ini sudah diproses sebelum bertindak."
```

### 2. Timeout

```yaml
# Sync
behavior:
  timeout_ms: 5000          # 5 detik
  timeout_action: return_503 | return_408 | return_error

# Async consumer processing timeout
behavior:
  processing_timeout_ms: 30000    # 30 detik per message
  timeout_action: nack_and_retry | nack_to_dlq
```

**Panduan timeout:**

| Tipe Operasi | Rekomendasi Timeout |
|---|---|
| Simple DB read/write | 1-3 detik |
| Multi-step business logic | 5-10 detik |
| External service call | 3-10 detik (sesuai SLA external) |
| Report/export generation | 30+ detik → pertimbangkan async |
| File upload/download | Sesuaikan dengan size constraint |

### 3. Retry Policy (Async)

```yaml
retry_policy:
  max_attempts: 3
  backoff: exponential
  initial_delay_ms: 1000        # 1 detik
  max_delay_ms: 30000           # 30 detik
  backoff_multiplier: 2.0
  # attempt 1: delay 1 detik
  # attempt 2: delay 2 detik
  # attempt 3: delay 4 detik → lalu ke DLQ
  
  retry_on:                     # error apa yang di-retry
    - connection_timeout
    - temporary_failure
  no_retry_on:                  # error yang langsung ke DLQ
    - validation_error
    - business_rule_violation
    - poison_message
```

**Kapan gunakan exponential vs fixed backoff:**
- **Exponential**: Default untuk semua retry — menghindari thundering herd
- **Fixed**: Hanya jika ada SLA ketat dan window retry yang sangat pendek

### 4. Dead Letter Queue (DLQ)

```yaml
dlq:
  enabled: true
  topic: <nama-topic>.dlq
  trigger_conditions:
    - max_attempts_exceeded
    - processing_timeout_exceeded
    - poison_message_detected
  
  action_on_dlq:
    alert: true
    alert_channel: "<slack channel / PagerDuty>"
    manual_review_required: true
    description: "Periksa log untuk message yang masuk DLQ. Root cause paling umum: [daftar kondisi yang diketahui]. Setelah diperbaiki, message bisa di-replay secara manual."
  
  retention_days: 7
```

**DLQ bukan optional** untuk async yang memiliki business impact. Tanpa DLQ, message yang gagal hilang selamanya.

### 5. Ordering Guarantee

```yaml
# Jika ordering diperlukan
behavior:
  ordering_guarantee: true
  ordering_key:
    field: user_id
    description: "Semua event dari user yang sama dijamin diproses secara berurutan. Event dari user berbeda bisa diproses paralel."
  ordering_scope: per_partition   # atau: global (lebih mahal)

# Jika ordering tidak diperlukan
behavior:
  ordering_guarantee: false
  note: "Consumer harus toleran terhadap out-of-order processing. Gunakan event timestamp untuk ordering logic jika diperlukan."
```

**Kapan ordering wajib:**
- State machine: event harus diproses berurutan (created → confirmed → shipped)
- Data integrity: update yang lebih baru tidak boleh diproses sebelum yang lebih lama

### 6. Backpressure (untuk high-throughput interface)

```yaml
backpressure:
  max_concurrent_consumers: 10
  max_messages_in_flight: 100
  consumer_pause_threshold: 0.8    # pause saat queue 80% penuh
  consumer_resume_threshold: 0.5   # resume saat queue turun ke 50%
```

Perlu didefinisikan hanya jika NFR throughput menyebabkan risiko consumer overload.

## Prosedur

### Langkah 1 — Tentukan Idempotency per Interface
Untuk setiap interface, jawab: *"Apakah operasi ini bisa dijalankan lebih dari sekali dengan aman?"*
- Jika tidak → wajib idempotent, tentukan idempotency key.

### Langkah 2 — Tentukan Timeout
- Berdasarkan NFR latency dari `global-context.md`.
- Jika tidak ada NFR spesifik, gunakan panduan di atas.

### Langkah 3 — Tentukan Retry & DLQ (untuk async)
1. Apakah kegagalan processing bisa bersifat transient? → retry diperlukan.
2. Apa yang terjadi setelah max retry tercapai? → DLQ diperlukan.
3. Siapa yang bertanggung jawab memonitor DLQ?

### Langkah 4 — Tentukan Ordering (untuk async)
1. Apakah ada state machine atau urutan kejadian yang harus dipertahankan?
2. Jika ya → tentukan partition key dan scope ordering.

### Langkah 5 — Verifikasi Behavior Contract Lengkap
- [ ] Idempotency: didefinisikan (Ya/Tidak) + key jika idempotent?
- [ ] Timeout: nilai konkret, bukan "reasonable timeout"?
- [ ] Retry: max attempts, backoff strategy, kondisi retry vs no-retry?
- [ ] DLQ: trigger condition, action yang harus diambil, retention?
- [ ] Ordering: guarantee (Ya/Tidak) + key jika Ya?

## Guardrail

> ❌ JANGAN: Biarkan retry policy sebagai "akan di-handle oleh infrastruktur."
> ✅ LAKUKAN: Definisikan secara eksplisit di contract — implementor tidak boleh menebak.

> ❌ JANGAN: Abaikan DLQ untuk async yang punya business impact.
> ✅ LAKUKAN: Setiap async interface dengan `at_least_once` wajib punya DLQ policy.

> ❌ JANGAN: Set ordering guarantee untuk semua event "biar aman."
> ✅ LAKUKAN: Ordering punya cost (partitioning constraint) — hanya set jika benar-benar diperlukan.

> ❌ JANGAN: Set idempotency_key ke field yang bisa berubah (timestamp, random value).
> ✅ LAKUKAN: Idempotency key harus stabil: order_id, user_id, atau client-generated UUID yang disimpan.
