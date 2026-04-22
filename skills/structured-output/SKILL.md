---
name: structured-output
description: "Gunakan saat agent perlu menghasilkan output dalam format terstruktur (JSON, YAML, tabel Markdown) yang dapat dikonsumsi oleh agent lain atau tool downstream. Agent tidak boleh berimprovisasi format. Trigger: output format, JSON output, YAML output, schema output, machine-readable, structured."
argument-hint: "Tentukan schema atau template output yang diharapkan. Skill ini memastikan output mengikuti format dengan ketat."
user-invocable: true
---
# Structured Output Thinking

Selalu hasilkan output dalam format yang terdefinisi. Tidak ada improvisasi schema. Output yang tidak mengikuti format adalah output yang salah.

## Kapan Digunakan
- Saat agent perlu menghasilkan output yang akan dikonsumsi agent lain
- Saat output harus machine-readable (YAML frontmatter, JSON block)
- Saat ada template output yang sudah ditetapkan di payload atau contract

## Prosedur

### Langkah 1 — Identifikasi Format Output yang Ditetapkan
1. Cek apakah ada schema atau template output yang terdefinisi di:
   - Payload file yang relevan (`db-payload.md`, `backend-payload.md`, dll)
   - Contract yang diproduksi (`produces` di YAML frontmatter)
   - Instruksi agent atau skill yang aktif
2. Jika tidak ada template: **gunakan format paling eksplisit yang tersedia** (YAML > JSON > Markdown tabel > narasi).
3. Jangan mulai menulis output sebelum format ditetapkan.

### Langkah 2 — Validasi Output Sebelum Menyimpan
Sebelum menyimpan atau menyerahkan output, verifikasi:

| Cek | Pertanyaan |
|---|---|
| Schema compliance | Apakah semua field wajib ada? |
| Tipe data | Apakah tipe data sesuai (string, number, boolean, array)? |
| Konsistensi nama | Apakah nama field konsisten dengan contract / template? |
| No extras | Apakah ada field yang tidak ada di schema? → Hapus |
| Valid syntax | Apakah YAML/JSON valid secara sintaks? |

### Langkah 3 — Format YAML yang Benar

```yaml
# ✅ BENAR
field_name: "nilai"
numeric_field: 42
boolean_field: true
array_field:
  - item_1
  - item_2
nested:
  key: value

# ❌ SALAH
field-name: nilai        # pakai underscore, bukan hyphen untuk keys
field_name: null         # null hanya jika memang nullable di schema
fieldName: nilai         # jangan camelCase di YAML keys
```

### Langkah 4 — Konsistensi Antar File
Jika output tersebar di multiple file (misal: 6 payload files):
- Gunakan field name yang identik untuk konsep yang sama.
- Contract ID yang sama harus ditulis dengan format yang identik di semua file.
- Versi yang sama harus konsisten — jangan ada `v1.0` di satu file dan `v1` di file lain.

## Guardrail

> ❌ JANGAN: Tambah field "bonus" yang tidak ada di schema karena merasa berguna.
> ✅ LAKUKAN: Ikuti schema — jika field tambahan diperlukan, ajukan perubahan schema dulu.

> ❌ JANGAN: Gunakan narasi panjang di mana YAML/JSON seharusnya digunakan.
> ✅ LAKUKAN: YAML untuk data terstruktur, narasi hanya untuk penjelasan konteks.

## Output saat Format Tidak Ditemukan

```
⚠️ Format output tidak terdefinisi untuk konteks ini.

Saya akan menggunakan format berikut sebagai default:
[tampilkan schema yang akan digunakan]

Konfirmasi sebelum saya lanjutkan, atau berikan template yang seharusnya.
```
