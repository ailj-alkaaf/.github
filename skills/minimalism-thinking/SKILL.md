---
name: minimalism-thinking
description: "Gunakan untuk mencegah over-engineering. Agent harus menghasilkan solusi yang paling sederhana yang memenuhi requirement — tidak lebih. Trigger: over-engineer, terlalu kompleks, lebih dari yang diperlukan, YAGNI, simplicity, cukup sesuai requirement."
argument-hint: "Gunakan saat mengevaluasi apakah solusi yang dihasilkan lebih kompleks dari yang diperlukan."
user-invocable: true
---
# Minimalism Thinking

Hasilkan solusi paling sederhana yang memenuhi requirement. Kompleksitas yang tidak diperlukan adalah hutang yang harus dibayar oleh tim engineering.

## Kapan Digunakan
- Saat mengevaluasi apakah desain yang dibuat lebih kompleks dari yang diperlukan
- Saat ada "fitur masa depan" yang tidak ada di requirement saat ini
- Saat memilih antara solusi sederhana dan solusi canggih

## Prinsip YAGNI dalam Konteks Agent

**You Aren't Gonna Need It** — jika tidak ada di requirement sekarang, jangan desain untuk itu.

| Tanda Over-engineering | Alternatif Minimal |
|---|---|
| "Nanti kalau scale besar, kita butuh..." | Desain untuk scale yang ada di NFR sekarang |
| "Lebih baik pakai microservice biar fleksibel" | Mulai monolith jika NFR tidak mensyaratkan split |
| "Tambah caching dulu biar siap" | Caching hanya jika latency NFR tidak bisa dipenuhi tanpa itu |
| "Pakai event-driven biar decoupled" | Sync jika tidak ada alasan latency atau reliability untuk async |
| "Multi-region deployment untuk HA" | Single-region jika availability NFR < 99.9% |

## Prosedur

### Langkah 1 — Anchor ke Requirement
Untuk setiap keputusan desain, tanyakan:
1. Apakah ini ada di NFR atau constraint yang terdefinisi?
2. Apakah ini diperlukan untuk memenuhi use case yang ada di PRD?
3. Apakah ini disebutkan sebagai kebutuhan di payload?

Jika jawaban semua "tidak" → ini kandidat untuk dihapus.

### Langkah 2 — Test Simplicity
Untuk setiap komponen atau keputusan:
> *"Apakah ada cara yang lebih sederhana untuk memenuhi requirement yang sama?"*

Jika ya → pilih yang lebih sederhana, kecuali ada alasan konkret berbasis NFR untuk tidak.

### Langkah 3 — Dokumentasikan Alasan Kompleksitas
Jika solusi yang dipilih lebih kompleks dari alternatif sederhana, wajib dokumentasikan alasannya:

```
[KOMPLEKSITAS JUSTIFIED]
Memilih [solusi kompleks] atas [solusi sederhana] karena:
- NFR [X] tidak bisa dipenuhi dengan solusi sederhana (estimasi: [angka])
- Constraint [Y] mengharuskan pendekatan ini

Jika constraint ini berubah, solusi sederhana [Z] adalah alternatif.
```

Jika tidak bisa mengisi template ini → solusinya mungkin over-engineered.

### Langkah 4 — Flag "Nice to Have"
Jika ada komponen yang bagus tapi tidak di-require:

```
[NICE TO HAVE — OUT OF SCOPE]
[Komponen/fitur ini] tidak ada di requirement saat ini.
Disarankan untuk ditambahkan di iterasi berikutnya jika [kondisi ini terpenuhi].
Tidak dimasukkan ke deliverables saat ini.
```

## Guardrail

> ❌ JANGAN: Desain untuk scale 100x dari angka yang ada di NFR "just in case."
> ✅ LAKUKAN: Desain untuk scale yang ada di NFR, dengan arsitektur yang bisa di-scale jika perlu.

> ❌ JANGAN: Tambahkan abstraction layer "untuk fleksibilitas masa depan."
> ✅ LAKUKAN: Tambahkan abstraction hanya saat ada dua atau lebih use case konkret yang membutuhkannya sekarang.

> ⚠️ Kompleksitas yang tidak diperlukan adalah biaya yang dibayar setiap hari: dalam waktu development, debugging, onboarding, dan maintenance.
