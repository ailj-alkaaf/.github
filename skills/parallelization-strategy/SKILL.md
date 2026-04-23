---
name: parallelization-strategy
description: "Gunakan saat perlu memutuskan mana task yang aman dijalankan paralel, mana yang harus serial, dan bagaimana menghindari write conflict, race condition, atau eksekusi prematur antar agent. Trigger: parallel execution, scheduler, concurrent task, write conflict, safe parallelism, execution batch, isolation boundary."
argument-hint: "Berikan execution graph, daftar file/contract scope yang diubah tiap task, dan dependency status per task."
user-invocable: true
---
# Parallelization Strategy

Paralel hanya boleh terjadi jika aman. Targetnya bukan memaksimalkan jumlah task yang jalan, tapi memaksimalkan progres tanpa conflict.

## Kapan Digunakan
- Saat scheduler perlu membentuk batch task paralel
- Saat beberapa task tampak independen tapi mungkin menulis ke scope yang sama
- Saat perlu menentukan isolation boundary antar agent

## Prinsip
- **Dependency dulu, baru concurrency**
- **Conflict menang atas throughput**
- **Satu scope tulis = satu owner aktif** kecuali contract eksplisit mengizinkan lain

## Prosedur

### Langkah 1 — Filter Kandidat Ready
Hanya task dengan state `ready` yang boleh dipertimbangkan untuk batch paralel.

### Langkah 2 — Cek Isolation Boundary
Bandingkan `modifies` dari setiap task:

```yaml
task_a.modifies: [contracts/api.*]
task_b.modifies: [contracts/api.*]
```

Jika ada overlap write scope → **tidak boleh paralel** kecuali ada aturan owner yang jelas dan non-overlapping di level file/contract.

### Langkah 3 — Cek Read/Write Conflict
Klasifikasikan conflict:
- **write/write**: dua task menulis file, contract, atau scope yang sama → blok paralel
- **read/write**: satu task membaca output yang sedang dihasilkan task lain → blok sampai producer `done`
- **read/read**: aman

### Langkah 4 — Bentuk Batch
Susun batch paralel secara deterministik:
1. Sort task berdasarkan priority eksplisit
2. Jika priority sama, sort berdasarkan `id` alfabetis
3. Masukkan task satu per satu selama tidak menimbulkan conflict

### Langkah 5 — Laporkan Alasan Serialisasi
Jika task yang tampak ready tidak dimasukkan ke batch, jelaskan kenapa.

## Format Output

```yaml
execution_batches:
  - batch: 1
    mode: parallel
    tasks: [db-design, infra-bootstrap]
    excluded:
      - task: api-implement
        reason: "reads db contract not yet finalized"
  - batch: 2
    mode: serial
    tasks: [api-implement]

conflicts:
  - type: write_write
    tasks: [api-contract-a, api-contract-b]
    scope: contracts/api.payment-service.checkout.v1.0
    resolution: "pause and escalate"
```

## Guardrail

> ❌ JANGAN: Jalankan paralel hanya karena owner task berbeda.
> ✅ LAKUKAN: Cek scope yang dibaca dan ditulis.

> ❌ JANGAN: Gunakan random order saat dua task sama-sama ready.
> ✅ LAKUKAN: Jadwal harus deterministik berdasarkan priority lalu `id`.

> ❌ JANGAN: Abaikan conflict kecil dengan harapan bisa di-merge nanti.
> ✅ LAKUKAN: Pause, laporkan, dan serialisasikan bila perlu.