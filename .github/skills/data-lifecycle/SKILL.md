---
name: data-lifecycle
description: "Gunakan saat perlu menentukan strategi lifecycle data yang terus tumbuh: pemisahan hot/warm/cold/archive, retention policy, partitioning berbasis waktu, atau pipeline housekeeping. Trigger: data tumbuh, retention, hot cold archive, housekeeping, data lama, partitioning, aging data."
argument-hint: "Deskripsikan entitas data, estimasi growth rate, dan pola aksesnya. Skill ini akan menentukan lifecycle stages dan strategi housekeeping."
user-invocable: true
---
# Data Lifecycle Strategy

Tentukan bagaimana data dikelola sepanjang hidupnya — dari aktif digunakan hingga diarsipkan atau dihapus. Mencegah database bloat dan query degradation sebelum terjadi.

## Kapan Digunakan
- Entitas data diprediksi tumbuh signifikan seiring waktu
- Ada data yang jarang diakses tapi tidak bisa dihapus (regulasi, audit)
- Query mulai lambat karena volume data yang besar
- Perlu menentukan kapan data "pensiun" dari storage utama

## Prosedur

### Langkah 1 — Proyeksi Growth & Access Pattern
Untuk setiap entitas data, estimasi:

| Dimensi | Pertanyaan |
|---|---|
| Volume awal | Berapa record di launch? |
| Growth rate | Berapa record baru per hari/bulan? |
| Proyeksi 1 tahun | Estimasi total volume |
| Proyeksi 3 tahun | Estimasi total volume |
| Read frequency | Seberapa sering data diakses setelah dibuat? |
| Access decay | Setelah berapa lama data jarang diakses? |
| Delete eligibility | Apakah data bisa dihapus? Kapan? |

> Jika proyeksi 1 tahun > 10 juta record atau growth > 100k/bulan → wajib lifecycle planning.

### Langkah 2 — Tentukan Lifecycle Stages

Gunakan 4 stage standar:

| Stage | Definisi | Karakteristik Storage | Contoh |
|---|---|---|---|
| **Hot** | Data aktif, sering diakses | Primary DB, full indexing, SSD | Transaksi bulan ini, order aktif |
| **Warm** | Data semi-aktif, sesekali diakses | Primary DB atau secondary, partial index | Transaksi 1–6 bulan lalu |
| **Cold** | Data jarang diakses, perlu disimpan | Cheaper storage, minimal index | Transaksi > 6 bulan, audit log lama |
| **Archive** | Data tidak pernah diakses, simpan untuk regulasi | Object storage / cold blob | Data > 2 tahun, log historis |

Tentukan **age threshold** per stage berdasarkan:
- Pola akses nyata (bukan asumsi)
- Regulasi retensi data yang berlaku
- Biaya storage vs frekuensi akses

### Langkah 3 — Tentukan Retention Policy
1. Berapa lama data harus disimpan? (regulasi, bisnis, hukum)
2. Apakah ada hard delete? Kapan? Siapa yang berwenang trigger?
3. Apakah ada soft delete + purge cycle?
4. Apakah data archive perlu bisa di-restore? Dalam berapa lama?

### Langkah 4 — Tentukan Housekeeping Mechanism
Pilih mekanisme untuk memindahkan data antar stage:

| Mekanisme | Kapan Dipakai |
|---|---|
| **Scheduled job / cron** | Pemindahan periodik (misal: tiap malam pindah data > 6 bulan ke cold) |
| **Event-triggered archival** | Data diarsip saat event tertentu (misal: order completed → archive setelah 90 hari) |
| **Partition pruning** | Drop partisi lama secara atomic (butuh partitioned table) |
| **TTL (Time-to-Live)** | Penghapusan otomatis oleh storage engine (cocok untuk cache, session, log) |

### Langkah 5 — Partitioning (jika relevan)
Jika volume Hot stage saja sudah besar (> 50 juta record atau query mulai degradasi):
- Tentukan **partition key**: biasanya field temporal (created_at, transaction_date)
- Tentukan **partition granularity**: by month, by quarter, by year
- Catat sebagai rekomendasi untuk tim database — bukan keputusan final architect (implementasi detail diserahkan engineering)

## Guardrail

> ⚠️ Output adalah **strategi dan kebijakan**, bukan DDL atau migration script.
> ✅ BENAR: "Data transaksi diprediksi tumbuh ~500k record/bulan → perlu partitioning berbasis waktu. Hot: 3 bulan terakhir. Cold: 3–24 bulan. Archive: > 24 bulan via nightly job."
> ❌ SALAH: "ALTER TABLE transactions PARTITION BY RANGE (YEAR(created_at))..."

## Output

```
### Data Lifecycle: [Nama Entitas]

**Growth Proyeksi**:
- Launch: [X] record
- 1 tahun: ~[Y] record ([Z] record/bulan)
- 3 tahun: ~[W] record

**Lifecycle Stages**:
| Stage | Threshold | Storage Target | Akses Diharapkan |
|-------|-----------|----------------|-----------------|
| Hot   | < [N] bulan | Primary DB | Tinggi |
| Warm  | [N]–[M] bulan | Primary DB / Secondary | Sedang |
| Cold  | [M]–[P] bulan | Cheaper storage | Rendah |
| Archive | > [P] bulan | Object storage | Sangat jarang / audit |

**Retention Policy**: Simpan [X] tahun. Hard delete: [Ya/Tidak — kondisi].
**Housekeeping**: [Mekanisme yang dipilih] — [frekuensi]
**Partitioning**: [Diperlukan / Tidak diperlukan] — [alasan]
```
