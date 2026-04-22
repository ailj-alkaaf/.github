---
name: version-awareness
description: "Gunakan untuk memastikan agent selalu mereferensikan versi contract yang eksplisit, tidak menggunakan 'latest', dan memahami kapan harus bump versi. Trigger: versi contract, version bump, contract version, latest, breaking change, backward compatible."
argument-hint: "Gunakan saat bekerja dengan contract yang memiliki versi, atau saat perlu mengubah contract."
user-invocable: true
---
# Version Awareness

Selalu gunakan versi contract yang eksplisit. Tidak ada "latest." Pahami kapan versi harus di-bump — dan jangan pernah overwrite contract tanpa bump.

## Kapan Digunakan
- Saat mereferensikan contract di payload atau implementasi
- Saat contract perlu diubah
- Saat ada ketidakcocokan versi antara `produces` dan `consumes`

## Format Versi Contract

```
<type>.<system-id>.<name>.v<major>.<minor>
```

| Komponen | Aturan |
|---|---|
| `type` | `api`, `db`, `event`, `ui` |
| `system-id` | kebab-case nama sistem/fitur |
| `name` | kebab-case nama spesifik contract |
| `v<major>.<minor>` | Selalu dua angka — `v1.0`, bukan `v1` atau `latest` |

## Kapan Bump Versi

| Perubahan | Tipe Bump | Contoh |
|---|---|---|
| Tambah field opsional baru | Minor (`v1.0` → `v1.1`) | Tambah field `metadata` yang nullable |
| Ubah field opsional | Minor | Perlebar tipe dari `int` ke `number` |
| Hapus field | **Major** (`v1.0` → `v2.0`) | Hapus field `legacy_id` |
| Ubah tipe field yang existing | **Major** | `user_id: string` → `user_id: int` |
| Ubah nama field | **Major** | `userId` → `user_id` |
| Ubah struktur response | **Major** | Dari flat ke nested object |
| Tambah field wajib baru | **Major** | Field baru yang tidak boleh null |

**Aturan Major bump:**
- Wajib sertakan migration note: apa yang berubah dan bagaimana consumer harus menyesuaikan.
- Semua `consumes` yang mereferensikan versi lama harus diupdate secara eksplisit.
- Tidak ada asumsi bahwa consumer "sudah tahu" ada breaking change.

## Prosedur

### Langkah 1 — Referensikan Versi Secara Eksplisit
```yaml
# ✅ BENAR
contracts:
  consumes:
    - api.payment-service.checkout.v1.0

# ❌ SALAH
contracts:
  consumes:
    - api.payment-service.checkout.latest  # tidak ada "latest"
    - api.payment-service.checkout         # tidak ada versi
    - api.payment-service.checkout.v1      # format tidak lengkap
```

### Langkah 2 — Cek Sebelum Mengubah Contract
Sebelum mengubah apapun di contract:
1. Apakah ini breaking change? → Major bump wajib.
2. Siapa saja yang `consumes` contract ini? → Semua harus diupdate.
3. Apakah ada agent lain yang sedang bekerja dengan versi lama? → Koordinasi dulu.

### Langkah 3 — Dokumentasikan Perubahan
Saat bump versi, tulis changelog di contract:

```yaml
# Contract Changelog
# v1.1 (2026-04-21): Tambah field opsional `metadata` di response
# v1.0 (2026-04-21): Initial contract
```

## Guardrail

> ❌ JANGAN: Overwrite contract yang sudah ada tanpa bump versi.
> ✅ LAKUKAN: Selalu bump versi, sekecil apapun perubahannya.

> ❌ JANGAN: Ubah contract lama di tempat — buat versi baru.
> ✅ LAKUKAN: Simpan versi lama sebagai referensi, buat file baru dengan versi baru.

> ⚠️ Contract yang di-overwrite tanpa bump adalah bug yang sangat sulit di-debug — karena tidak ada cara tahu "ini contract yang mana yang dipakai."
