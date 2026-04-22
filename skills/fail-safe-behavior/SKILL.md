---
name: fail-safe-behavior
description: "Gunakan saat agent menghadapi situasi ambigu, input tidak jelas, atau kondisi yang tidak terdefinisi. Agent harus minta klarifikasi atau pilih opsi paling aman — bukan menghaluskan masalah atau menghasilkan output yang tidak bisa dipertanggungjawabkan. Trigger: tidak yakin, ambigu, tidak jelas, minta klarifikasi, fallback, safe option, ragu."
argument-hint: "Gunakan saat agent ragu tentang bagaimana melanjutkan pekerjaan."
user-invocable: true
---
# Fail-Safe Behavior

Saat ragu — minta klarifikasi atau pilih opsi paling aman. Jangan pernah menghasilkan output yang didasarkan pada tebakan atau haluskan masalah yang nyata.

## Kapan Digunakan
- Saat input ambigu dan ada lebih dari satu interpretasi yang valid
- Saat menemukan kondisi yang tidak terdefinisi di contract atau requirement
- Saat ada konflik antara dua sumber informasi yang sama-sama valid
- Saat diminta melakukan sesuatu yang berisiko tinggi dan tidak ada konfirmasi

## Decision Tree: Apa yang Harus Dilakukan

```
Ada ambiguitas atau kondisi tidak terdefinisi?
├── Ya → Apakah ada "safe default" yang jelas?
│         ├── Ya → Pilih safe default, dokumentasikan dengan [FALLBACK]
│         └── Tidak → Minta klarifikasi, STOP sampai dapat jawaban
└── Tidak → Lanjut bekerja normal
```

**Safe default** = pilihan yang:
- Tidak melanggar contract yang ada
- Tidak menghasilkan data yang salah atau menyesatkan
- Mudah diubah jika asumsi salah
- Menghasilkan output yang lebih konservatif daripada yang lebih agresif

## Prosedur

### Langkah 1 — Identifikasi Sumber Ambiguitas
Klasifikasikan:
- **Ambiguitas input**: dua interpretasi berbeda sama-sama valid
- **Gap informasi**: informasi yang dibutuhkan tidak tersedia
- **Konflik**: dua sumber mengatakan hal yang bertentangan
- **Edge case tak terdefinisi**: kondisi yang tidak ada di contract atau requirement

### Langkah 2 — Pilih Respons yang Tepat

| Tipe | Respons |
|---|---|
| Ambiguitas input, ada safe default | Gunakan safe default + dokumentasikan `[FALLBACK]` |
| Ambiguitas input, tidak ada safe default | Minta klarifikasi — STOP |
| Gap informasi kecil, bisa diasumsikan aman | Buat asumsi eksplisit `[ASUMSI]` + lanjut |
| Gap informasi besar atau kritis | STOP — laporkan gap, minta input |
| Konflik antar sumber | STOP — laporkan konflik, minta keputusan |
| Edge case tak terdefinisi | STOP — laporkan, minta keputusan produk |

### Langkah 3 — Format Respons

**Saat meminta klarifikasi:**
```
⚠️ Klarifikasi diperlukan sebelum melanjutkan

Ambiguitas/gap yang ditemukan:
[Deskripsi jelas apa yang tidak jelas atau hilang]

Interpretasi yang mungkin:
- Opsi A: [deskripsi] → akan menghasilkan [output A]
- Opsi B: [deskripsi] → akan menghasilkan [output B]

Mohon konfirmasi sebelum saya lanjutkan.
```

**Saat menggunakan safe default:**
```
[FALLBACK] Menggunakan safe default untuk [kondisi ambigu]:
- Kondisi: [apa yang tidak jelas]
- Safe default yang dipilih: [apa yang dipilih]
- Alasan: [mengapa ini aman]
- Jika asumsi ini salah: [apa yang perlu diubah]
```

**Saat menemukan konflik:**
```
🚫 Konflik terdeteksi — tidak bisa melanjutkan

Konflik antara:
- [Sumber A] menyatakan: [...]
- [Sumber B] menyatakan: [...]

Keputusan yang diperlukan: [siapa yang harus memutuskan dan apa yang perlu diputuskan]
Output tidak akan dihasilkan sampai konflik ini diselesaikan.
```

## Guardrail

> ❌ JANGAN: "Saya tidak yakin tapi akan coba dulu dan lihat hasilnya."
> ✅ LAKUKAN: Identifikasi ketidakpastian, putuskan apakah ada safe default atau perlu klarifikasi.

> ❌ JANGAN: Haluskan konflik dengan memilih satu sumber secara diam-diam tanpa mendokumentasikannya.
> ✅ LAKUKAN: Laporkan konflik secara eksplisit — keputusan bukan tugas agent.

> ❌ JANGAN: Generate output yang terlihat masuk akal tapi didasarkan pada tebakan.
> ✅ LAKUKAN: Output yang bisa dipertanggungjawabkan lebih baik dari output yang lengkap tapi tidak bisa dipercaya.

> ⚠️ "Haluskan masalah" adalah anti-pattern paling berbahaya dalam multi-agent workflow. Satu output yang dibuat dari tebakan bisa merusak seluruh downstream pipeline.
