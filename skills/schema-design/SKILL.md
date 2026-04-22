---
name: schema-design
description: "Gunakan saat perlu merancang struktur tabel, menentukan relasi antar entitas, dan memutuskan normalization vs denormalization. Skill ini memandu keputusan structural — bukan syntax. Trigger: schema, tabel, kolom, relasi, normalization, denormalization, foreign key, entity design."
argument-hint: "Berikan domain model (entitas dan relasi high-level) serta read/write pattern utama."
user-invocable: true
---
# Schema Design

Rancang struktur data berdasarkan query pattern dan constraint bisnis — bukan berdasarkan preferensi atau kebiasaan. Setiap keputusan structural harus bisa dijustifikasi.

## Kapan Digunakan
- Saat merancang tabel baru dari domain model
- Saat memutuskan normalization vs denormalization
- Saat menentukan tipe data, constraint, dan relasi antar entitas

## Prinsip Desain Schema

### 1. Mulai dari Query Pattern, Bukan Entitas
Tanyakan: *"Query apa yang paling sering dijalankan terhadap data ini?"*

Schema yang baik adalah schema yang membuat query paling penting menjadi efisien — bukan schema yang paling "bersih" secara teori.

```
Query pattern → struktur tabel
Bukan: teori normalisasi → struktur tabel
```

### 2. Normalization vs Denormalization Decision Tree

```
Apakah data ini sering di-update?
├── Ya (sering update) → Normalize
│   Alasan: update satu tempat, tidak ada anomali
└── Tidak (jarang update, sering dibaca) → Pertimbangkan denormalize
    Apakah query butuh join ke > 2 tabel untuk data ini?
    ├── Ya, dan latency kritis → Denormalize
    └── Tidak → Normalize
```

| Kondisi | Rekomendasi | Alasan |
|---|---|---|
| Data diupdate sering | Normalize | Menghindari update anomaly |
| Read-heavy, jarang update | Denormalize sebagian | Mengurangi join overhead |
| Data dipakai di banyak tempat dengan shape berbeda | Normalize + view/materialized view | Single source of truth |
| Reporting / analytics | Denormalize | Flat structure lebih efisien untuk aggregation |
| Transactional (OLTP) | Normalize sampai 3NF | Konsistensi dan integritas |

### 3. Tipe Data — Pilih yang Paling Tepat

| Kebutuhan | Rekomendasi | Hindari |
|---|---|---|
| Identifier unik | `UUID` (gen_random_uuid()) | Auto-increment integer untuk sistem terdistribusi |
| Waktu dengan timezone | `TIMESTAMPTZ` | `TIMESTAMP` tanpa TZ |
| Waktu tanpa timezone (event lokal) | `TIMESTAMP` | `VARCHAR` untuk waktu |
| Uang / finansial | `NUMERIC(precision, scale)` | `FLOAT`, `DOUBLE` (presisi tidak akurat) |
| Status / enum kecil | `VARCHAR` dengan CHECK atau native ENUM | Integer code tanpa label |
| Teks pendek (< 255 char) | `VARCHAR(n)` | `TEXT` jika panjang sudah diketahui |
| Teks panjang / tidak terbatas | `TEXT` | `VARCHAR(MAX)` |
| JSON semi-structured | `JSONB` (PostgreSQL) | `JSON` (tidak diindeks) atau `TEXT` |
| Boolean | `BOOLEAN` | `SMALLINT` atau `CHAR(1)` |

### 4. Constraint Wajib

Setiap tabel harus memiliki:

```sql
-- Wajib ada
id          UUID        NOT NULL DEFAULT gen_random_uuid(),
created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

CONSTRAINT pk_<nama_tabel> PRIMARY KEY (id)
```

Constraint tambahan berdasarkan kebutuhan:
- `UNIQUE` — untuk field yang secara bisnis harus unik
- `NOT NULL` — default untuk semua field kecuali ada alasan eksplisit nullable
- `CHECK` — untuk validasi domain (misal: `amount > 0`, `status IN ('active', 'inactive')`)
- `FOREIGN KEY` — untuk semua relasi ke tabel lain, dengan `ON DELETE` policy yang eksplisit

### 5. Foreign Key — Tentukan ON DELETE Policy

| Kondisi | Policy | Contoh |
|---|---|---|
| Child tidak bermakna tanpa parent | `CASCADE` | Order items tanpa order |
| Child boleh exist tanpa parent | `SET NULL` | User profile tanpa user (edge case) |
| Child harus diclean up manual | `RESTRICT` | Invoice tanpa customer — cegah delete customer yang punya invoice |

### 6. Relasi Many-to-Many
Selalu gunakan junction table — jangan simpan array of IDs di kolom:

```sql
-- ✅ BENAR
CREATE TABLE user_roles (
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT pk_user_roles PRIMARY KEY (user_id, role_id)
);

-- ❌ SALAH
ALTER TABLE users ADD COLUMN role_ids UUID[];  -- susah di-query, susah di-join
```

## Prosedur

### Langkah 1 — Identifikasi Entitas dan Relasi
1. List semua entitas dari domain model.
2. Tentukan relasi: one-to-one, one-to-many, many-to-many.
3. Tentukan siapa yang "owns" data — entitas mana yang menjadi source of truth.

### Langkah 2 — Tentukan Query Pattern per Entitas
Untuk setiap entitas, jawab:
- Query SELECT paling sering: filter by apa? sort by apa?
- Insert/Update pattern: batch atau single row?
- Apakah ada aggregation yang sering dijalankan?

### Langkah 3 — Tentukan Normalization Level
Berdasarkan query pattern di atas, gunakan decision tree.
Dokumentasikan keputusan: *"[entitas X] di-normalize karena [...] / di-denormalize karena [...]"*

### Langkah 4 — Rancang Kolom
Per kolom:
1. Tentukan nama (snake_case, deskriptif, tidak ambigu)
2. Tentukan tipe data menggunakan tabel di atas
3. Tentukan nullability (default: NOT NULL)
4. Tentukan constraint yang berlaku

### Langkah 5 — Validasi Schema
Sebelum finalize, cek:
- [ ] Apakah setiap tabel punya `id`, `created_at`, `updated_at`?
- [ ] Apakah semua FK punya `ON DELETE` policy yang eksplisit?
- [ ] Apakah tipe data finansial menggunakan `NUMERIC`, bukan `FLOAT`?
- [ ] Apakah tidak ada kolom `status` dengan tipe integer tanpa label?
- [ ] Apakah nama kolom konsisten (tidak ada campuran camelCase dan snake_case)?

## Guardrail

> ❌ JANGAN: Denormalize "karena lebih mudah di-query" tanpa menganalisis update frequency.
> ✅ LAKUKAN: Justifikasikan denormalization berdasarkan data bahwa field tersebut jarang diupdate.

> ❌ JANGAN: Gunakan `FLOAT` atau `DOUBLE` untuk nilai finansial.
> ✅ LAKUKAN: `NUMERIC(19, 4)` atau sesuaikan dengan presisi bisnis yang dibutuhkan.

> ❌ JANGAN: Tambahkan kolom `data JSONB` sebagai catch-all untuk "fleksibilitas."
> ✅ LAKUKAN: Kolom JSONB hanya jika schema field-nya genuinely variable dan tidak bisa diprediksi.
