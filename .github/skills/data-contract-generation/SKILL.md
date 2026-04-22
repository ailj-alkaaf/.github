---
name: data-contract-generation
description: "Gunakan saat perlu menghasilkan data contract per entitas: setiap field dengan nama, tipe, nullable, semantik, dan constraint. Output harus tidak ambigu dan bisa dikonsumsi semua agent downstream tanpa pertanyaan. Trigger: data contract, field contract, DB contract, semantik field, nullable contract."
argument-hint: "Berikan schema tabel yang sudah dirancang. Skill ini mengubah schema menjadi contract yang machine-readable dan human-readable."
user-invocable: true
---
# Data Contract Generation

Setiap field harus punya semantik yang tidak bisa ditafsirkan ganda. Satu contract = satu source of truth untuk satu entitas. Semua agent downstream harus bisa bekerja dari contract ini tanpa bertanya.

## Kapan Digunakan
- Setelah schema dirancang, sebelum Backend atau QA mulai bekerja
- Saat ada ambiguitas tentang makna sebuah field
- Saat perlu memastikan field naming konsisten antara DB dan API

## Prinsip Data Contract

### 1. Satu Contract = Satu Entitas
Jangan campur dua entitas dalam satu contract. Jika ada relasi, referensikan dengan `contract_id`.

### 2. Semantik Bukan Nama
Kolom `status` di contract harus menjelaskan *apa artinya* — bukan hanya menyebut "status":

```yaml
# ❌ BURUK — tidak menjelaskan apa-apa
- name: status
  type: varchar
  description: "Status"

# ✅ BAIK — semantik jelas
- name: status
  type: varchar
  description: "Status lifecycle order: 'pending' = belum dibayar, 'paid' = pembayaran dikonfirmasi, 'shipped' = sudah dikirim, 'completed' = diterima buyer, 'cancelled' = dibatalkan"
  allowed_values:
    - pending
    - paid
    - shipped
    - completed
    - cancelled
```

### 3. Nullable Harus Dijustifikasi
Nullable bukan default — setiap field nullable harus ada alasannya:

```yaml
- name: deleted_at
  type: timestamptz
  nullable: true
  nullable_reason: "NULL = record aktif; NOT NULL = record telah di-soft-delete"
```

### 4. Constraint Harus Lengkap
Contract harus mencerminkan semua constraint yang ada di schema — bukan hanya tipe data:

```yaml
- name: amount
  type: numeric(19,4)
  nullable: false
  constraint: "amount > 0"
  description: "Jumlah transaksi dalam satuan terkecil mata uang (contoh: 10000.0000 = Rp 10.000)"
```

## Format Contract

```yaml
contract_id: db.<system-id>.<nama-entitas>.v<major>.<minor>
entity: <NamaEntitas>
table_name: <nama_tabel>
description: >
  <Deskripsi bisnis entitas ini — satu paragraf, jelaskan kapan record ini dibuat,
  oleh siapa, dan apa lifecycle-nya.>
db_contract_version: v<major>.<minor>
created: YYYY-MM-DD
changelog:
  - version: v1.0
    date: YYYY-MM-DD
    changes: "Initial contract"

fields:
  - name: <nama_kolom>
    type: <tipe_data_sql>
    nullable: <true|false>
    nullable_reason: <wajib diisi jika nullable: true>
    default: <nilai default jika ada>
    description: "<semantik field ini — BUKAN hanya nama kolom>"
    constraint: "<constraint SQL yang berlaku>"
    example: <contoh nilai valid>
    allowed_values: <list jika ada enum/check constraint>

relationships:
  - field: <nama_kolom_fk>
    type: <many-to-one | one-to-one | many-to-many>
    references:
      contract_id: db.<system-id>.<entitas-lain>.v<major>.<minor>
      table: <nama_tabel_lain>
      column: <nama_kolom_lain>
    on_delete: <CASCADE|SET NULL|RESTRICT>
    on_update: <CASCADE|SET NULL|RESTRICT>

indexes:
  - name: idx_<nama_tabel>_<kolom>
    columns: [<kolom1>, <kolom2>]
    type: <btree|gin|partial>
    purpose: "<query pattern yang dilayani index ini>"

produced_by: db-payload
consumed_by:
  - backend-payload
  - qa-payload
```

## Prosedur

### Langkah 1 — Draft Field List dari DDL
Untuk setiap kolom di DDL:
1. Salin nama dan tipe data.
2. Tentukan nullable berdasarkan `NOT NULL` constraint.
3. Catat semua constraint (`PK`, `FK`, `UNIQUE`, `CHECK`, `DEFAULT`).

### Langkah 2 — Tulis Semantik per Field
Untuk setiap field, jawab:
- *"Apa arti bisnis dari field ini?"*
- *"Kapan field ini berubah nilai?"*
- *"Apa yang terjadi jika field ini NULL?" (jika nullable)*
- *"Apa nilai yang valid untuk field ini?"*

### Langkah 3 — Tentukan Allowed Values
Untuk field yang nilainya terbatas (status, tipe, kategori):
- List semua nilai yang valid.
- Jelaskan makna bisnis tiap nilai.
- Tandai nilai yang deprecated (jika ada).

### Langkah 4 — Verifikasi Contract Completeness
Sebelum menyerahkan contract, cek:
- [ ] Semua field punya `description` yang substantif (bukan hanya nama kolom diulang)?
- [ ] Semua field nullable punya `nullable_reason`?
- [ ] Semua field dengan enum/status punya `allowed_values`?
- [ ] Semua FK punya `relationships` entry dengan `on_delete` policy?
- [ ] `contract_id` mengikuti format `db.<system-id>.<nama>.v<major>.<minor>`?
- [ ] `consumed_by` sudah diisi dengan role yang akan menggunakan contract ini?

### Langkah 5 — Align dengan API Contract (jika tersedia)
Jika ada API contract draft:
1. Bandingkan nama field DB dengan nama field di API contract.
2. Jika ada perbedaan naming — dokumentasikan mapping-nya:
   ```yaml
   api_field_mapping:
     - db_field: user_id
       api_field: userId
       note: "API menggunakan camelCase, DB menggunakan snake_case"
   ```

## Guardrail

> ❌ JANGAN: Tulis `description: "User ID"` untuk field `user_id`. Itu bukan semantik.
> ✅ LAKUKAN: `description: "UUID user yang membuat transaksi ini. Referensi ke tabel users."` 

> ❌ JANGAN: Biarkan `nullable: true` tanpa `nullable_reason`.
> ✅ LAKUKAN: Setiap nullable field harus menjelaskan apa artinya ketika nilainya NULL.

> ❌ JANGAN: Gabungkan contract dua entitas dalam satu file karena "berhubungan erat."
> ✅ LAKUKAN: Satu file = satu entitas. Relasi direpresentasikan via `relationships`.
