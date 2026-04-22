---
name: migration-strategy
description: "Gunakan saat perlu membuat migration database: up (perubahan baru) dan down (rollback). Setiap migration harus aman, reversible jika memungkinkan, dan disertai safety note. Trigger: migration, up migration, down migration, rollback, schema change, ALTER TABLE, schema versioning."
argument-hint: "Berikan schema yang perlu di-migrate dan status schema saat ini (jika ada)."
user-invocable: true
---
# Migration Strategy

Setiap perubahan schema harus melalui migration yang tertulis, bernomor, dan memiliki rollback plan. Tidak ada perubahan schema ad-hoc langsung ke production.

## Kapan Digunakan
- Saat membuat schema baru (initial migration)
- Saat mengubah schema yang sudah ada (ALTER, DROP, ADD)
- Saat perlu merencanakan rollback dari perubahan schema

## Klasifikasi Migration berdasarkan Risiko

| Tipe Perubahan | Risiko | Safety Level |
|---|---|---|
| `CREATE TABLE` baru | Rendah | ✅ Safe — tidak menyentuh data existing |
| `ADD COLUMN nullable` | Rendah | ✅ Safe — tidak breaking |
| `ADD COLUMN NOT NULL dengan DEFAULT` | Medium | ⚠️ Hati-hati — lock tabel saat backfill di large table |
| `ADD COLUMN NOT NULL tanpa DEFAULT` | Tinggi | 🚫 Berbahaya — gagal jika ada row existing |
| `CREATE INDEX` (regular) | Medium | ⚠️ Hati-hati — lock tabel saat build index |
| `CREATE INDEX CONCURRENTLY` | Rendah | ✅ Safe — tidak lock tabel |
| `DROP COLUMN` | Tinggi | 🚫 Data loss — wajib konfirmasi |
| `ALTER COLUMN` tipe data | Tinggi | 🚫 Bisa data loss — perlu cast |
| `RENAME COLUMN` | Tinggi | 🚫 Breaking — semua query yang pakai nama lama rusak |
| `DROP TABLE` | Sangat Tinggi | 🚫🚫 Tidak bisa di-rollback jika data hilang |
| `TRUNCATE TABLE` | Sangat Tinggi | 🚫🚫 Tidak bisa di-rollback |

## Prosedur

### Langkah 1 — Klasifikasi Risiko Migration
Sebelum menulis migration:
1. Identifikasi semua operasi yang akan dilakukan.
2. Klasifikasikan setiap operasi menggunakan tabel di atas.
3. Jika ada operasi risiko Tinggi/Sangat Tinggi → **nyatakan secara eksplisit** di safety note.

### Langkah 2 — Tentukan apakah Rollback Mungkin
```
Apakah down migration bisa restore data ke state sebelumnya?
├── Ya → Tulis down migration lengkap
└── Tidak (contoh: DROP TABLE, DROP COLUMN dengan data)
    → Tandai sebagai "IRREVERSIBLE"
    → Tulis langkah mitigasi (backup sebelum jalankan)
    → Down migration hanya restore struktur, bukan data
```

### Langkah 3 — Tulis Migration

#### Format Migration

```sql
-- ============================================================
-- MIGRATION: <nomor>_<nama_deskriptif>
-- Version:   <db_contract_version>
-- Created:   YYYY-MM-DD
-- Author:    Database Engineer
-- 
-- Description:
--   <Apa yang berubah dan mengapa>
--
-- Safety:
--   Risk level: <Low|Medium|High|Critical>
--   Data loss:  <Yes|No|Possible>
--   Lock:       <Table lock|Row lock|None>
--   Reversible: <Yes|No — [alasan jika No]>
--   Pre-conditions: <apa yang harus benar sebelum migration dijalankan>
-- ============================================================

-- === UP MIGRATION ===
BEGIN;

[SQL statements]

COMMIT;

-- === DOWN MIGRATION (ROLLBACK) ===
-- ⚠️  [IRREVERSIBLE jika berlaku — jelaskan apa yang tidak bisa di-restore]
BEGIN;

[SQL statements untuk rollback]

COMMIT;
```

### Langkah 4 — Safety Checklist Sebelum Finalize

| Cek | Pertanyaan |
|---|---|
| Pre-conditions | Apakah ada kondisi yang harus benar sebelum migration dijalankan? |
| Table size | Apakah table yang di-ALTER memiliki > 1 juta row? → pertimbangkan `CONCURRENTLY` atau batch |
| Application compatibility | Apakah kode aplikasi yang sedang berjalan kompatibel dengan schema baru? |
| Backup | Apakah ada data yang bisa hilang? → wajib backup sebelum jalankan |
| Rollout order | Apakah perlu deploy aplikasi baru sebelum atau sesudah migration? |

### Langkah 5 — Tentukan Rollout Order
Untuk setiap migration, tentukan urutan deployment yang aman:

| Skenario | Urutan |
|---|---|
| ADD COLUMN nullable | Migration dulu → deploy aplikasi |
| ADD COLUMN NOT NULL | Deploy aplikasi dengan default dulu → migration → remove default |
| RENAME COLUMN | Deploy aplikasi yang support kedua nama → migration rename → deploy aplikasi hapus nama lama |
| DROP COLUMN | Deploy aplikasi yang tidak pakai kolom → migration drop kolom |

## Pattern Migration Aman untuk Kasus Umum

### Add NOT NULL Column ke Large Table

```sql
-- Step 1: Add column nullable dulu (tidak lock lama)
ALTER TABLE orders ADD COLUMN shipping_address TEXT;

-- Step 2: Backfill data (batch jika tabel besar)
UPDATE orders SET shipping_address = '' WHERE shipping_address IS NULL;

-- Step 3: Add NOT NULL constraint
ALTER TABLE orders ALTER COLUMN shipping_address SET NOT NULL;
```

### Add Index ke Large Table tanpa Lock

```sql
-- Gunakan CONCURRENTLY — tidak lock tabel
CREATE INDEX CONCURRENTLY idx_orders_user_id ON orders(user_id);

-- Down:
DROP INDEX CONCURRENTLY IF EXISTS idx_orders_user_id;
```

### Rename Column Aman (Backward Compatible)

```sql
-- Step 1: Add new column
ALTER TABLE users ADD COLUMN full_name VARCHAR(255);

-- Step 2: Backfill
UPDATE users SET full_name = name WHERE full_name IS NULL;

-- Step 3: Setelah aplikasi tidak pakai kolom lama:
-- ALTER TABLE users DROP COLUMN name;
-- (ini migration terpisah, setelah deploy aplikasi baru)
```

## Guardrail

> ❌ JANGAN: Tulis `DROP COLUMN` tanpa safety note bahwa data bisa hilang.
> ✅ LAKUKAN: Tandai `Data loss: Yes`, sertakan instruksi backup sebelum jalankan.

> ❌ JANGAN: `ADD COLUMN NOT NULL` tanpa DEFAULT ke tabel yang sudah ada data.
> ✅ LAKUKAN: Add nullable dulu, backfill, baru set NOT NULL.

> ❌ JANGAN: `CREATE INDEX` reguler (bukan CONCURRENTLY) di production table besar.
> ✅ LAKUKAN: `CREATE INDEX CONCURRENTLY` untuk tabel > 100K rows.

> ❌ JANGAN: Tulis migration tanpa down migration (kecuali memang irreversible).
> ✅ LAKUKAN: Selalu sertakan down migration — rollback harus bisa dilakukan kapanpun.
