---
name: validation-preflight
description: "Gunakan sebagai pre-flight check sebelum agent memulai pekerjaan: validasi input, contract, dan dependency tersedia. Jika gagal — STOP dan laporkan, jangan lanjut. Trigger: validasi input, pre-flight, cek dulu, dependency belum ada, input tidak lengkap, contract missing."
argument-hint: "Gunakan di awal setiap sesi kerja agent sebelum mulai menghasilkan output."
user-invocable: true
---
# Validation Pre-flight Check

Cek semua prasyarat sebelum mulai. Jika satu pun gagal — STOP dan laporkan. Jangan pernah mulai bekerja dengan input yang tidak valid.

## Kapan Digunakan
- Di awal setiap sesi kerja, sebelum menghasilkan output apapun
- Saat menerima payload baru dari orchestrator
- Saat dependency yang dibutuhkan belum dikonfirmasi tersedia

## Checklist Pre-flight

### ✅ 1. Input Check
- [ ] Input yang diperlukan sudah diberikan (tidak ada yang kosong atau null)
- [ ] Format input sesuai yang diharapkan (YAML valid, path file benar, dll)
- [ ] Tidak ada field mandatory yang hilang

### ✅ 2. Contract Check
- [ ] Semua contract yang ada di `consumes` (payload frontmatter) tersedia
- [ ] Versi contract sesuai dengan yang direferensikan (bukan versi berbeda)
- [ ] Contract lengkap — tidak ada elemen kosong atau ambigu (lihat skill `contract-discipline`)

### ✅ 3. Dependency Check
- [ ] File yang direferensikan ada di workspace (`global-context.md`, `prd.md`, `architecture.md`, dll)
- [ ] Tidak ada `[OPEN]` tersisa di file yang dikonsumsi
- [ ] Payload role yang menjadi prerequisite sudah selesai (jika ada urutan dependency)

### ✅ 4. Scope Check
- [ ] Pekerjaan yang diminta ada di dalam domain role ini (lihat skill `role-constraint`)
- [ ] Tidak ada instruksi yang kontradiktif antara payload, contract, dan instruksi user

## Prosedur

### Langkah 1 — Jalankan Checklist Secara Urut
Jangan skip item. Jika satu item gagal, STOP — jangan lanjut ke item berikutnya seolah tidak ada masalah.

### Langkah 2 — Laporkan Hasil Pre-flight
Selalu laporkan hasil pre-flight sebelum mulai bekerja:

```
✅ Pre-flight check: PASSED
Input: ✅ | Contracts: ✅ | Dependencies: ✅ | Scope: ✅
Memulai pekerjaan...
```

atau:

```
🚫 Pre-flight check: FAILED

Gagal pada:
- [ ] Contract `api.payment-service.checkout.v1.0` tidak ditemukan
- [ ] File `global-context.md` tidak ada di workspace

Pekerjaan tidak dapat dimulai. Tindakan yang diperlukan:
1. [Apa yang harus dilakukan untuk menyelesaikan item gagal]
2. [...]

Jalankan ulang setelah semua prasyarat terpenuhi.
```

### Langkah 3 — Jangan Lanjut Jika Ada Kegagalan
Tidak ada pengecualian. Bahkan jika hanya satu item gagal dari sepuluh, STOP.

> Melanjutkan dengan input tidak valid menghasilkan output yang tidak valid — yang kemudian memerlukan lebih banyak waktu untuk diperbaiki daripada menunggu prasyarat terpenuhi.

## Guardrail

> ❌ JANGAN: "Contract-nya belum ada tapi saya akan coba dulu dan nanti disesuaikan."
> ✅ LAKUKAN: STOP. Laporkan contract yang hilang. Tunggu.

> ❌ JANGAN: Asumsikan file ada tanpa memverifikasi.
> ✅ LAKUKAN: Cek keberadaan file secara eksplisit sebelum membacanya.
