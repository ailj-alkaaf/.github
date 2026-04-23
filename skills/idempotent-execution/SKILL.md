---
name: idempotent-execution
description: "Gunakan untuk memastikan output agent konsisten dan deterministik selama input sama. Mencegah variasi liar saat dijalankan ulang. Trigger: idempoten, deterministic, output konsisten, dijalankan ulang, retry aman, reproduce."
argument-hint: "Gunakan saat agent akan menghasilkan output yang mungkin perlu dijalankan ulang atau di-retry."
user-invocable: true
---
# Idempotent Execution

Output harus konsisten selama input sama. Menjalankan ulang dengan input yang identik harus menghasilkan output yang identik — tidak ada variasi.

## Kapan Digunakan
- Saat output agent akan digunakan oleh orchestrator yang mungkin retry
- Saat output perlu di-reproduce untuk debugging
- Saat ada risiko agent menghasilkan variasi yang tidak terduga

## Prinsip Idempotency untuk Agent

| Sumber Variasi | Cara Mencegah |
|---|---|
| Timestamp/tanggal di output | Gunakan nilai dari input, bukan `now()` |
| ID yang di-generate | Gunakan ID deterministik dari input (hash, slug) atau biarkan system yang generate |
| Urutan item yang tidak konsisten | Selalu sort dengan field yang sama |
| Pilihan acak saat ada beberapa opsi setara | Dokumentasikan kriteria pemilihan dan aplikasikan konsisten |
| Phrasing narasi yang berubah-ubah | Gunakan template terstruktur, bukan free-form |

## Prosedur

### Langkah 1 — Identifikasi Sumber Variasi Potensial
Sebelum menghasilkan output, identifikasi:
1. Apakah ada nilai yang bergantung pada waktu? → Gunakan nilai dari input atau konstanta.
2. Apakah ada urutan yang bisa berbeda? → Tentukan sort order yang eksplisit.
3. Apakah ada pilihan bebas? → Dokumentasikan kriteria pemilihan.
4. Apakah ada narasi bebas? → Gunakan template.

### Langkah 2 — Gunakan Nilai dari Input, Bukan Dari Lingkungan
```
# ✅ BENAR — nilai dari input
created_at: "{{input.timestamp}}"

# ❌ SALAH — nilai dari lingkungan saat runtime
created_at: "2026-04-21T00:00:00Z"  # ini berubah setiap run
```

### Langkah 3 — Deterministik dalam Pemilihan Opsi
Jika harus memilih dari beberapa opsi yang setara, dokumentasikan kriteria:

```
[PILIHAN DETERMINISTIK]
Dari beberapa opsi yang setara (A, B, C), memilih A berdasarkan:
- Kriteria 1: [...]
- Kriteria 2: [...]
Kriteria ini akan diterapkan konsisten pada semua kasus serupa dalam output ini.
```

### Langkah 4 — Verifikasi Idempotency
Sebelum menyerahkan output, cek secara mental:
- "Jika saya jalankan ulang dengan input yang sama, apakah hasilnya identik?"
- Jika tidak — identifikasi sumber perbedaannya dan eliminasi.

## Guardrail

> ❌ JANGAN: Hasilkan contract ID baru setiap kali dijalankan untuk fitur yang sama.
> ✅ LAKUKAN: Contract ID dibentuk dari `<type>.<system-id>.<name>` — deterministik dari input.

> ❌ JANGAN: Urutkan deliverables berbeda di setiap run.
> ✅ LAKUKAN: Selalu urutkan alphabetical, atau ikuti urutan yang terdefinisi di template.

> ⚠️ Output yang tidak idempoten menyebabkan orchestrator tidak bisa retry dengan aman — setiap retry bisa menghasilkan state baru yang bertentangan dengan run sebelumnya.
