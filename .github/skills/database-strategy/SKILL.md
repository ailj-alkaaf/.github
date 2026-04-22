---
name: database-strategy
description: "Gunakan saat perlu menentukan sharding strategy, read replica, indexing utama, atau performance management database pada level arsitektur. Trigger: sharding, read replica, index strategy, database performance, write-heavy, read-heavy, scale database, bottleneck database."
argument-hint: "Deskripsikan entitas data, volume, dan pola read/write. Skill ini akan menentukan sharding, replica, dan indexing strategy."
user-invocable: true
---
# Database Strategy (Architecture Level)

Tentukan strategi database yang menjawab kebutuhan skala dan performa — tanpa masuk ke detail implementasi SQL/DDL.

## Kapan Digunakan
- Read/write ratio tidak seimbang dan berpotensi menjadi bottleneck
- Volume data atau throughput melebihi kapasitas single node
- Perlu menentukan apakah butuh sharding, read replica, atau caching
- Perlu memilih storage type yang tepat per entitas

## Prosedur

### Langkah 1 — Klasifikasi Read/Write Pattern

Untuk setiap entitas atau service, tentukan:

| Dimensi | Nilai | Implikasi |
|---|---|---|
| Read/Write ratio | [X] read : [Y] write | Ratio > 10:1 → kandidat read replica |
| Write throughput | [N] writes/detik | > 1k/s → pertimbangkan write separation |
| Query pattern | Point lookup / Range scan / Aggregation | Memengaruhi indexing strategy |
| Consistency need | Strong / Eventual | Menentukan apakah replica lag bisa diterima |
| Latency requirement | < [Xms] p95 | Menentukan kebutuhan cache layer |

### Langkah 2 — Tentukan Storage Type

Pilih storage type berdasarkan karakteristik data:

| Karakteristik | Storage yang Tepat |
|---|---|
| Relasional, transaksi ACID, join kompleks | Relational DB (PostgreSQL, MySQL) |
| Dokumen semi-struktural, schema fleksibel | Document DB (MongoDB) |
| Key-value, cache, session, counter | In-memory store (Redis) |
| Time-series (metrics, events, logs) | Time-series DB atau partitioned relational |
| File besar, blob, backup | Object storage (S3-compatible) |
| Full-text search | Search engine (Elasticsearch, OpenSearch) |
| Graf / relasi kompleks antar entity | Graph DB (jika benar-benar perlu) |

> ⚠️ Default ke relational DB kecuali ada alasan kuat untuk tidak. Jangan pilih storage eksotis hanya karena "menarik".

### Langkah 3 — Evaluasi Sharding (jika diperlukan)

Sharding diperlukan jika salah satu kondisi terpenuhi:
- Volume data single table > 500 juta record dan terus tumbuh
- Write throughput > batas single node (biasanya > 5–10k writes/s sustained)
- Query latency mulai degradasi meski sudah dioptimasi dengan index dan partitioning

Jika sharding diperlukan, tentukan:
1. **Shard key**: field yang menentukan distribusi data
   - Kandidat baik: field dengan high cardinality, sering ada di WHERE clause, tidak perlu cross-shard join
   - Contoh: `user_id`, `tenant_id`, `region`
   - Hindari: field monoton (auto-increment) → menyebabkan hotspot
2. **Sharding strategy**:
   - **Hash sharding**: distribusi merata, tapi range query jadi mahal
   - **Range sharding**: range query efisien, tapi risiko hotspot jika distribusi tidak merata
   - **Directory/lookup sharding**: fleksibel, tapi butuh shard catalog service
3. **Cross-shard concern**: identifikasi operasi yang butuh data dari multiple shard — ini harus diminimalkan.

### Langkah 4 — Read Replica & Caching

**Read Replica** diperlukan jika:
- Read/write ratio > 5:1
- Ada query analytics/reporting yang tidak boleh membebani primary
- SLA read berbeda dengan write (read boleh eventual consistent)

**Caching Layer** diperlukan jika:
- Data yang sama dibaca berulang kali (high read, low mutation)
- Latency requirement < 50ms
- Bisa terima eventual consistency dengan TTL

Tentukan:
- Cache granularity: object-level, query-level, atau page-level?
- Invalidation strategy: TTL, event-driven invalidation, atau write-through?
- Cache miss behavior: fallback ke DB, atau error jika cache miss saat degradasi?

### Langkah 5 — Indexing Strategy (High-Level)

Identifikasi query pattern utama dan tentukan indexing arah:
- **Query filter utama**: field apa yang paling sering ada di WHERE/JOIN
- **Sort requirement**: field apa yang sering di-ORDER BY
- **Write cost consideration**: index memperlambat write — jangan over-index
- **Composite index hint**: jika ada multi-field filter yang sering bersamaan

> ⚠️ Index detail (nama index, type, DDL) adalah tugas engineering — di sini cukup arah.

## Guardrail

> ⚠️ Output adalah **keputusan strategi arsitektur**, bukan konfigurasi database.
> ✅ BENAR: "Tabel `transactions` perlu read replica karena ratio 20:1. Cache Redis untuk profile user dengan TTL 5 menit."
> ❌ SALAH: "CREATE INDEX idx_user_id ON transactions(user_id) WHERE status='active';"

## Output

```
### Database Strategy: [Service / Entitas]

**Storage Type**: [Pilihan] — [Alasan]
**Read/Write Pattern**: [X] read : [Y] write — [karakteristik]

**Sharding**: [Tidak perlu / Diperlukan]
- Shard key: [field] — [alasan]
- Strategy: Hash / Range / Directory
- Cross-shard concern: [ada / tidak — detail]

**Read Replica**: [Ya / Tidak] — [alasan]
**Caching**: [Ya / Tidak]
- Granularity: [object/query/page]
- Invalidation: [TTL Xs / event-driven / write-through]

**Indexing Direction**:
- Filter utama: [field-field]
- Sort utama: [field]
- Catatan: [over-index risk, composite hint]
```
