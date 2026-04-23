---
name: async-interface-design
description: "Gunakan saat perlu mendefinisikan contract untuk komunikasi asynchronous: event, messaging, pub/sub. Mencakup topic definition, payload schema, producer/consumer, delivery guarantee, dan DLQ policy. Trigger: event contract, messaging contract, pub/sub, Kafka topic, event-driven, async interface."
argument-hint: "Berikan keputusan async pattern dari architect (event/queue/pub-sub), service yang terlibat, dan DB contract untuk field mapping."
user-invocable: true
---
# Async Interface Design

Definisikan contract komunikasi asynchronous dengan presisi — payload schema, delivery guarantee, retry policy, dan DLQ harus terdokumentasi. Consumer tidak boleh bertanya setelah membaca contract ini.

## Kapan Digunakan
- Saat mendefinisikan event contract (domain event, integration event)
- Saat mendefinisikan messaging contract (queue, pub/sub)
- Saat ada komunikasi fire-and-forget atau event-driven antar service

## Prinsip Desain Async Interface

### 1. Jenis Async Communication
Keputusan pola async **sudah dibuat oleh architect** — baca dari `architecture.md`. Jangan override.

| Pola | Kapan Digunakan | Contoh |
|------|----------------|--------|
| Event (pub/sub) | State change yang perlu diketahui multiple consumer | `order.created`, `payment.confirmed` |
| Queue (point-to-point) | Task yang perlu diproses tepat satu consumer | Email sending, PDF generation |
| Request-Reply async | Long-running operation dengan callback | Export data, video processing |

### 2. Event Naming Convention
```
# Format: <domain>.<entity>.<past-tense-verb>
order.created          ← bukan create_order, bukan OrderCreated
payment.confirmed
user.deactivated
shipment.delivered

# ❌ SALAH
createOrder            ← present tense
order_created          ← underscore, bukan titik
OrderCreated           ← PascalCase
process-payment        ← verb, bukan state change
```

### 3. Event vs Command
Penting untuk dibedakan dalam contract:

| | Event | Command |
|--|-------|---------|
| Nama | `order.created` (past tense) | `send-notification` (imperative) |
| Producer tahu consumer? | Tidak — broadcast | Ya — directed |
| Consumer | 0..N | Tepat 1 |
| Arti | "Ini sudah terjadi" | "Tolong lakukan ini" |
| Contoh | `payment.confirmed` | `generate-invoice` |

### 4. Payload Design
```yaml
# ✅ BENAR — event payload berisi cukup info untuk consumer bertindak tanpa query balik
order_created:
  order_id: uuid        # identifier
  user_id: uuid         # siapa yang create
  amount: number        # berapa
  items: array          # apa saja
  created_at: timestamp # kapan

# ❌ BURUK — terlalu minimal, consumer harus query balik
order_created:
  order_id: uuid        # consumer harus fetch seluruh order data
```

**Aturan payload:**
- Cukup lengkap agar consumer bisa bertindak **tanpa harus query DB atau service lain**.
- Jangan include data yang sensitif dan tidak dibutuhkan consumer (GDPR/privacy concern).
- Jangan include data yang berubah-ubah dan bukan state saat event terjadi.

### 5. Delivery Guarantee
| Guarantee | Artinya | Konsekuensi untuk Consumer |
|-----------|---------|--------------------------|
| `at_most_once` | Mungkin hilang, tidak pernah duplikat | Consumer tidak perlu idempotent |
| `at_least_once` | Tidak hilang, mungkin duplikat | **Consumer HARUS idempotent** |
| `exactly_once` | Tidak hilang, tidak duplikat | Paling sulit diimplementasi — hanya jika benar-benar dibutuhkan |

> Default recommendation: `at_least_once` + **idempotent consumer** — lebih reliable dan lebih mudah diimplementasi daripada exactly-once.

### 6. Topic Naming Convention
```
# Format: <environment>.<domain>.<entity>.<verb>
production.order.order.created
production.payment.transaction.confirmed

# Short format (jika single environment):
order.created
payment.transaction.confirmed

# DLQ convention:
order.created.dlq
```

## Prosedur

### Langkah 1 — Identifikasi Seluruh Async Interface
List semua pasangan (producer → consumer) dengan komunikasi async dari interaction flow.

### Langkah 2 — Per Interface: Klasifikasikan Pola
- Event atau Command?
- Delivery guarantee yang diperlukan?
- Ordering diperlukan? (jika ya, partition key apa?)

### Langkah 3 — Per Interface: Rancang Payload
1. List semua field yang consumer butuhkan untuk bertindak.
2. Untuk setiap field: nama, tipe, nullable, semantik.
3. Petakan ke DB contract yang relevan.

### Langkah 4 — Per Interface: Tentukan Behavior
Lihat skill `behavior-contract` untuk menentukan:
- Retry policy
- DLQ policy
- Idempotency key

### Langkah 5 — Verifikasi Contract Completeness
- [ ] Topic name mengikuti convention?
- [ ] Producer dan semua consumer terdidentifikasi?
- [ ] Delivery guarantee terdefinisi?
- [ ] Jika `at_least_once` — apakah consumer contract menyebut idempotency key?
- [ ] DLQ policy terdefinisi — apa yang terjadi saat pesan masuk DLQ?
- [ ] Ordering guarantee terdefinisi?

## Guardrail

> ❌ JANGAN: Buat event dengan payload minimal ("hanya ID") karena "consumer bisa fetch sendiri."
> ✅ LAKUKAN: Payload cukup lengkap untuk consumer bertindak — kurangi chatty inter-service calls.

> ❌ JANGAN: Asumsikan exactly-once tanpa memverifikasi apakah infrastruktur messaging mendukungnya.
> ✅ LAKUKAN: Default ke at-least-once + idempotent consumer — ini lebih reliable.

> ❌ JANGAN: Buat satu event yang mencampur state dari beberapa aggregate (`order_and_payment_created`).
> ✅ LAKUKAN: Satu event = satu domain state change dari satu aggregate.

> ❌ JANGAN: Include data sensitif (password hash, credit card number) di event payload.
> ✅ LAKUKAN: Event payload hanya berisi data yang consumer butuhkan dan boleh melihat.
