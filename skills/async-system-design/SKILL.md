---
name: async-system-design
description: "Gunakan saat perlu menentukan kapan proses harus async, memilih pola async yang tepat (job queue, cron, worker, event listener, saga), atau menganalisis dampak async ke konsistensi dan UX. Trigger: async, background job, queue, event-driven, cron, worker, listener, saga, fire-and-forget."
argument-hint: "Deskripsikan proses atau use case yang perlu dievaluasi. Skill ini akan menentukan apakah perlu async dan pola mana yang paling tepat."
user-invocable: true
---
# Asynchronous System Design

Tentukan kapan sebuah proses harus dijalankan secara async, dan pilih pola yang tepat berdasarkan karakteristik workload — bukan preferensi teknologi.

## Kapan Digunakan
- Ada proses yang berpotensi memperlambat user request
- Perlu menentukan apakah suatu operasi bisa dipisah dari request cycle
- Memilih antara job queue, cron, worker, event listener, atau saga

## Prosedur

### Langkah 1 — Klasifikasi Workload
Untuk setiap proses, jawab 4 pertanyaan:

| Pertanyaan | Sync jika | Async jika |
|---|---|---|
| Apakah user harus menunggu hasilnya? | Ya | Tidak |
| Apakah latency proses ini memengaruhi UX? | > 200ms dampak nyata | Bisa dipisah |
| Apakah proses ini bisa gagal tanpa menggagalkan request utama? | Tidak | Ya |
| Apakah proses ini perlu diulang jika gagal (retry)? | Tidak kritis | Ya |

> Jika 2+ jawaban mengarah ke Async → proses ini adalah kandidat async.

### Langkah 2 — Pilih Pola Async

Gunakan decision tree berikut:

```
Apakah dipicu oleh aksi user langsung?
├── Ya → Apakah perlu guarantee at-least-once delivery?
│         ├── Ya  → Dispatch Job (job queue dengan retry)
│         └── Tidak → Fire-and-forget (sederhana, tanpa guarantee)
└── Tidak → Apakah dipicu oleh perubahan state/data?
            ├── Ya  → Event Listener / Domain Event
            └── Tidak → Apakah terjadwal berbasis waktu?
                        ├── Ya  → Cron Job
                        └── Tidak → Apakah perlu paralel/batch processing?
                                    ├── Ya  → Worker-based (pool of workers)
                                    └── Multi-step dengan kompensasi → Saga
```

### Langkah 3 — Definisikan Kontrak Async

Untuk setiap proses async yang dipilih, dokumentasikan:
1. **Trigger**: apa yang memulai proses ini
2. **Payload**: data minimum yang dibutuhkan worker
3. **Retry strategy**: berapa kali, backoff policy
4. **Dead letter**: apa yang terjadi jika semua retry gagal
5. **Idempotency**: apakah proses aman dijalankan lebih dari sekali?
6. **Consistency model**: eventual consistent — apa yang user lihat sementara proses berjalan?

### Langkah 4 — Dampak ke UX & Konsistensi
- Tentukan feedback yang diterima user saat proses di-queue (spinner, status "sedang diproses", notifikasi, dll).
- Identifikasi window eventual consistency: berapa lama sampai data konsisten?
- Tentukan apakah ada kompensasi jika proses gagal permanen (rollback, notifikasi error, manual retry UI).

## Guardrail

> ⚠️ Output adalah **keputusan strategi**, bukan konfigurasi teknis.
> ✅ BENAR: "Proses upload dipisah: metadata save = sync, file processing = async via job queue. Alasan: menghindari latency tinggi di user request."
> ❌ SALAH: "Pakai Redis Bull queue dengan concurrency 5 dan delay 1000ms."

> ⚠️ Jangan async semua hal — proses yang hasilnya langsung dibutuhkan user harus tetap sync.

## Output

```
### Async Decision: [Nama Proses]

**Klasifikasi**: User-facing (sync) / Background (async)
**Pola Dipilih**: Dispatch Job / Cron / Worker / Event Listener / Saga / Fire-and-forget
**Alasan**: [kenapa pola ini, bukan yang lain]
**Trade-off**: [apa yang dikorbankan dengan pilihan ini]

**Kontrak**:
- Trigger: ...
- Retry: ... kali, backoff: ...
- Dead letter: ...
- Idempoten: Ya / Tidak — [alasan]
- Consistency window: ...

**UX saat async**: [apa yang user lihat sementara proses berjalan]
**Kompensasi jika gagal permanen**: ...
```
