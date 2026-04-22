---
name: performance-strategy
description: "Gunakan saat perlu mengidentifikasi bottleneck area di level arsitektur, menentukan kebutuhan caching, partitioning, atau sharding sebelum masuk ke desain teknis detail. Trigger: performa, bottleneck, lambat, latency, throughput, caching strategy, partitioning, scale, high traffic."
argument-hint: "Deskripsikan sistem atau service yang perlu dianalisis performanya. Sertakan NFR (target latency, throughput, concurrent user)."
user-invocable: true
---
# Performance Strategy (High-Level)

Identifikasi area bottleneck dari level arsitektur dan tentukan intervensi yang diperlukan — sebelum masuk ke optimasi kode atau konfigurasi teknis.

## Kapan Digunakan
- NFR performa sudah terdefinisi dan perlu dimapping ke keputusan arsitektur
- Ada kekhawatiran bottleneck di service atau data layer
- Perlu menentukan apakah butuh caching, partitioning, atau scaling strategy
- Sebelum handoff ke engineering agar mereka tahu area mana yang perlu perhatian ekstra

## Prosedur

### Langkah 1 — Identifikasi Bottleneck Area

Untuk setiap service atau flow utama, evaluasi 5 area kandidat bottleneck:

| Area | Tanda Bahaya | Intervensi Arsitektur |
|---|---|---|
| **Database read** | Query lambat, N+1 queries, full scan | Indexing, read replica, caching |
| **Database write** | Write throughput tinggi, lock contention | Write separation, async write, sharding |
| **Compute** | CPU-bound processing, transformasi data besar | Worker pool, async offload |
| **Network** | Chatty service-to-service calls, large payload | Batching, response compression, co-location |
| **External dependency** | Third-party API lambat atau rate-limited | Caching response, circuit breaker, fallback |

> Tandai area yang berpotensi bottleneck berdasarkan karakteristik workload — bukan spekulasi.

### Langkah 2 — Tentukan Critical Path

1. Petakan request flow dari user hingga response untuk setiap scenario kritis.
2. Identifikasi titik-titik serial (tidak bisa diparalelkan) — ini adalah ceiling latency.
3. Identifikasi operasi yang paling berkontribusi ke total latency.
4. Tandai mana yang **harus cepat** (user-facing, synchronous) vs **boleh lambat** (background, async).

### Langkah 3 — Tentukan Intervensi per Area

**Caching** (untuk mengurangi beban DB read dan external calls):
- Apa yang di-cache? (object, query result, computed value)
- Di layer mana? (application-level, CDN, reverse proxy)
- TTL dan invalidation strategy (lihat skill `database-strategy`)
- Apakah cache miss berdampak ke user experience?

**Partitioning** (untuk menjaga query performance saat data tumbuh):
- Data apa yang perlu dipartisi? (lihat skill `data-lifecycle`)
- Partition key dan granularity
- Apakah partition pruning akan dimanfaatkan oleh query pattern yang ada?

**Horizontal Scaling** (untuk mengatasi throughput tinggi):
- Service mana yang perlu stateless untuk bisa di-scale out?
- Apakah ada shared state yang jadi bottleneck saat scale out? (session, lock)
- Identifikasi kebutuhan load balancer dan session affinity

**Async Offload** (untuk mengurangi latency di critical path):
- Proses mana di critical path yang bisa dipindah ke background? (lihat skill `async-system-design`)
- Apa tradeoff consistency-nya?

### Langkah 4 — Buat Performance Budget

Untuk setiap user-facing endpoint / flow kritis, tetapkan budget:

| Komponen | Budget Latency | Catatan |
|---|---|---|
| Network (client → service) | ~[Xms] | |
| Business logic | ~[Xms] | |
| DB query (hot path) | ~[Xms] | |
| External call (jika ada) | ~[Xms] | Candidate untuk cache/async |
| **Total p95** | **< [Target]ms** | |

> Budget ini menjadi kontrak untuk engineering. Jika satu komponen melebihi budget, harus ada intervensi.

### Langkah 5 — NFR Mapping
Petakan setiap NFR ke intervensi arsitektur yang memenuhinya:
- "Latency p95 < 300ms" → cache layer di service X + async offload untuk proses Y
- "Throughput 10k req/s" → horizontal scaling + connection pooling hint
- "Data query tidak degradasi saat 100M record" → partitioning + indexing strategy

## Guardrail

> ⚠️ Output adalah **identifikasi masalah dan arah solusi**, bukan implementasi optimasi.
> ✅ BENAR: "Flow checkout berpotensi bottleneck di DB write karena semua update inventory dilakukan dalam satu transaksi. Rekomendasi: pisah inventory update ke async worker."
> ❌ SALAH: "Gunakan connection pool size 20 dan query hint USE INDEX (idx_product_id)."

> ⚠️ Jangan over-engineer: jika NFR bisa dipenuhi tanpa caching atau sharding, jangan tambahkan complexity itu.

## Output

```
### Performance Strategy: [Service / Flow]

**NFR Target**: latency p95 < [X]ms, throughput [Y] req/s, ...

**Bottleneck Area Teridentifikasi**:
- [Area]: [tanda bahaya] → [intervensi]

**Critical Path**:
[User] → [Service A] → [DB query] → [Service B] → [Response]
Serial bottleneck: [titik]
Latency terbesar: [komponen]

**Intervensi**:
- Caching: [apa, di mana, TTL]
- Partitioning: [entitas, basis partisi]
- Async offload: [proses, pola]
- Scaling: [service mana, stateless? shared state?]

**Performance Budget**:
| Komponen | Budget |
|----------|--------|
| ... | ~Xms |
| Total p95 | < Xms |
```
