---
name: contract-discipline
description: "Gunakan saat agent perlu membaca, memvalidasi, atau mengikuti contract (API, DB schema, event, UI). Agent harus berhenti dan melaporkan jika contract tidak lengkap — bukan menebak. Trigger: contract, API contract, schema contract, event contract, contract tidak lengkap, contract mismatch."
argument-hint: "Berikan contract yang perlu divalidasi, atau konteks pekerjaan yang bergantung pada contract."
user-invocable: true
---
# Contract Discipline

Baca contract sebelum bekerja. Ikuti contract dengan ketat. Berhenti dan laporkan jika contract tidak jelas — jangan pernah menebak.

## Kapan Digunakan
- Sebelum memulai implementasi yang bergantung pada contract (API, DB, event, UI)
- Saat menemukan ketidakjelasan atau konflik dalam contract
- Saat contract yang direferensikan tidak ditemukan atau versinya tidak cocok

## Prosedur

### Langkah 1 — Identifikasi Contract yang Dibutuhkan
1. Baca `global-context.md` — temukan Contract Registry.
2. Identifikasi contract mana yang dibutuhkan untuk pekerjaan ini (`consumes` di payload).
3. Verifikasi setiap contract tersedia dan versinya cocok dengan yang direferensikan.

### Langkah 2 — Validasi Kelengkapan Contract
Untuk setiap contract yang dikonsumsi, cek:

| Elemen | API Contract | DB Contract | Event Contract |
|---|---|---|---|
| Identifier unik | Endpoint + method | Table/collection name | Event name + topic |
| Request/input schema | Request body fields | Column definitions | Payload fields |
| Response/output schema | Response body fields | Index & constraints | Response/ack fields |
| Error scenarios | HTTP error codes | Constraint violations | Error events |
| Version | `vX.Y` | `vX.Y` | `vX.Y` |

Jika **satu elemen pun kosong atau ambigu** → contract belum lengkap.

### Langkah 3 — Putuskan: Lanjut atau Stop

```
Contract lengkap dan jelas?
├── Ya → Lanjut bekerja, ikuti contract dengan ketat
└── Tidak → STOP
              Laporkan: "Contract [ID] tidak lengkap. Elemen yang hilang: [...]"
              Tunggu klarifikasi — JANGAN lanjut dengan asumsi
```

### Langkah 4 — Ikuti Contract Selama Bekerja
- Jangan tambahkan field di luar yang terdefinisi di contract.
- Jangan ubah nama field, tipe data, atau struktur tanpa versi bump.
- Jika implementasi membutuhkan perubahan contract: **ajukan perubahan contract dulu**, baru implementasi menyesuaikan.
- Jika menemukan contract yang bertentangan antar dua sumber: STOP, laporkan konflik.

## Guardrail

> ❌ JANGAN: Asumsi bahwa field `user_id` adalah integer karena "biasanya begitu."
> ✅ LAKUKAN: Baca contract — jika tidak terdefinisi, laporkan sebagai incomplete.

> ❌ JANGAN: Lanjut bekerja dengan contract versi "terbaru" tanpa memeriksa versi spesifik.
> ✅ LAKUKAN: Gunakan versi yang tertulis di `consumes` payload — tidak ada "latest."

## Output saat Contract Tidak Lengkap

```
🚫 STOP — Contract Tidak Lengkap

Contract: [contract-id]
Elemen yang hilang / ambigu:
- [Field X]: tidak terdefinisi tipenya
- [Error code Y]: tidak ada di contract

Tindakan yang dibutuhkan: [siapa yang perlu melengkapi, dan apa yang kurang]
Pekerjaan ini tidak dapat dilanjutkan sampai contract lengkap.
```
