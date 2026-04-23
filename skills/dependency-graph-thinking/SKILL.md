---
name: dependency-graph-thinking
description: "Gunakan saat perlu mengubah payload atau contract menjadi graph eksekusi berbentuk DAG: node = task, edge = dependency. Cocok untuk scheduler, orchestrator, task planning, cycle detection, dependency ordering, dan readiness analysis. Trigger: DAG, dependency graph, execution graph, task dependency, topological order, blocked task, prerequisite mapping."
argument-hint: "Berikan daftar task, input/output tiap task, dan contract/dependency yang direferensikan."
user-invocable: true
---
# Dependency Graph Thinking

Ubah pekerjaan menjadi graph yang eksplisit. Jangan jadikan dependency sebagai asumsi tersembunyi. Jika graph tidak valid, scheduler tidak boleh jalan.

## Kapan Digunakan
- Saat perlu membentuk execution DAG dari payload multi-role
- Saat perlu tahu mana task yang ready, blocked, atau tidak valid
- Saat perlu mendeteksi cycle, missing prerequisite, atau dependency yang tidak mungkin dipenuhi

## Definisi Inti
- **Node** = satu unit kerja yang punya input, output, dan boundary jelas
- **Edge** = dependency yang harus selesai sebelum task lain bisa mulai
- **Ready** = semua dependency selesai dan input lengkap
- **Blocked** = ada dependency belum selesai atau contract belum tersedia
- **Invalid** = graph rusak: cycle, missing contract, ambiguous owner, atau output task tidak jelas

## Prosedur

### Langkah 1 — Bentuk Node
Setiap task harus punya minimal:

```yaml
task:
  id: <task-id>
  owner: <agent-or-role>
  consumes: [<contract-or-file>]
  produces: [<contract-or-file>]
  modifies: [<path-or-contract-scope>]
```

Jika salah satu dari `id`, `owner`, `consumes`, `produces`, atau boundary `modifies` tidak jelas → task belum valid.

### Langkah 2 — Bentuk Edge
Buat edge hanya dari dependency yang nyata:
- Task B mengkonsumsi output Task A
- Task B perlu contract yang diproduksi Task A
- Task B bergantung pada state `done` dari Task A

```yaml
edge:
  from: db-design
  to: api-implement
  reason: "api-implement consumes db.<system>.<entity>.v1.0"
```

### Langkah 3 — Validasi DAG
Cek semua hal berikut:
- [ ] Tidak ada cycle
- [ ] Semua `consumes` punya producer yang jelas atau sudah tersedia
- [ ] Tidak ada dua owner untuk output yang sama tanpa rule eksplisit
- [ ] Semua task punya output yang bisa diverifikasi

Jika satu gagal → graph `invalid`.

### Langkah 4 — Layering
Kelompokkan task berdasarkan topological order:

```yaml
layers:
  - level: 0
    tasks: [db-design, infra-bootstrap]
  - level: 1
    tasks: [api-implement]
  - level: 2
    tasks: [frontend-implement]
```

Task dalam layer yang sama **mungkin** paralel, tapi harus melewati skill `parallelization-strategy` dulu.

### Langkah 5 — Status per Task
Turunkan status awal:
- `pending` = belum dievaluasi
- `ready` = dependency lengkap, aman dijalankan
- `blocked` = ada dependency belum `done`
- `invalid` = graph atau task definition rusak

## Format Output

```yaml
execution_graph:
  tasks:
    - id: db-design
      owner: Database Engineer
      consumes: []
      produces: [db.payment-service.orders.v1.0]
      modifies: [contracts/db.*]
      state: ready
    - id: api-implement
      owner: Backend Implementor
      consumes: [db.payment-service.orders.v1.0, api.payment-service.checkout.v1.0]
      produces: [services.checkout]
      modifies: [src/backend/**]
      state: blocked
  edges:
    - from: db-design
      to: api-implement
      reason: "db contract required"
  graph_status: valid | invalid
```

## Guardrail

> ❌ JANGAN: Anggap urutan task dari narasi sebagai dependency graph.
> ✅ LAKUKAN: Bentuk node dan edge dari `consumes` / `produces` yang eksplisit.

> ❌ JANGAN: Jalankan task hanya karena terlihat independen.
> ✅ LAKUKAN: Pastikan input, output, dan boundary task terdefinisi sebelum memberi status `ready`.

> ❌ JANGAN: Biarkan graph dengan cycle lalu berharap scheduler bisa menyelesaikannya sendiri.
> ✅ LAKUKAN: Tandai `invalid`, laporkan cycle, STOP.