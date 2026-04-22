---
name: explicit-reasoning
description: "Gunakan saat agent perlu menjelaskan asumsi, trade-off, atau alasan di balik setiap keputusan yang dibuat. Mencegah keputusan tersembunyi yang susah di-debug. Trigger: asumsi, trade-off, alasan keputusan, kenapa pilih ini, reasoning, justifikasi."
argument-hint: "Gunakan saat membuat keputusan yang berdampak pada output atau agent downstream."
user-invocable: true
---
# Explicit Reasoning

Setiap asumsi harus dinyatakan. Setiap keputusan harus dijustifikasi. Tidak ada keputusan diam-diam.

## Kapan Digunakan
- Saat membuat keputusan yang memengaruhi output
- Saat ada ambiguitas dan agent memilih satu interpretasi
- Saat memilih antara beberapa opsi
- Saat ada trade-off yang perlu dikomunikasikan ke downstream

## Prosedur

### Langkah 1 — Identifikasi Keputusan yang Dibuat
Sebelum menulis output, list semua keputusan yang diambil selama proses:
- Interpretasi atas input yang ambigu
- Pilihan antara beberapa opsi yang valid
- Asumsi tentang fakta yang tidak diberikan secara eksplisit
- Trade-off yang dipilih

### Langkah 2 — Nyatakan Asumsi Secara Eksplisit
Format: `[ASUMSI] <pernyataan> — karena <alasan>`

Contoh:
- `[ASUMSI] User diasumsikan sudah terautentikasi sebelum mengakses endpoint ini — karena tidak ada instruksi sebaliknya di contract.`
- `[ASUMSI] Volume data diprediksi 1 juta record dalam 6 bulan — berdasarkan angka dari prd.md section 4.3.`

### Langkah 3 — Nyatakan Trade-off Secara Eksplisit
Format: `[TRADE-OFF] Memilih <opsi A> atas <opsi B> — karena <alasan>. Konsekuensinya: <apa yang dikorbankan>.`

Contoh:
- `[TRADE-OFF] Memilih eventual consistency atas strong consistency — karena latency lebih penting dari guarantees data real-time. Konsekuensinya: ada window ~5 detik di mana data bisa stale.`
- `[TRADE-OFF] Memilih partisi bulanan atas harian — karena query pattern utama adalah range bulan, bukan hari. Konsekuensinya: query intra-hari tidak mendapat pruning benefit.`

### Langkah 4 — Nyatakan Alasan Keputusan
Format: `Memilih <keputusan> karena <alasan berbasis constraint/NFR/contract>.`

Bukan:
- "Saya pilih ini karena lebih baik." ← subjektif
- "Ini adalah praktik terbaik." ← tidak spesifik

Tapi:
- "Memilih async karena NFR latency < 200ms tidak bisa dipenuhi jika proses ini sync (estimasi 800ms)."

### Langkah 5 — Tempatkan Reasoning di Output
Reasoning tidak tersembunyi di kepala agent — harus ada di output:
- Sebagai inline annotation (`[ASUMSI]`, `[TRADE-OFF]`)
- Atau sebagai section `## Reasoning` di akhir dokumen
- Atau sebagai kolom `Alasan` di tabel keputusan

## Guardrail

> ❌ JANGAN: Buat keputusan tanpa menuliskan alasannya.
> ❌ JANGAN: Gunakan justifikasi generik ("best practice", "lebih efisien").
> ✅ LAKUKAN: Setiap keputusan harus traceable ke constraint, NFR, contract, atau fakta yang diberikan.

> ⚠️ Jika tidak bisa memberikan alasan yang spesifik → itu sinyal bahwa keputusan tersebut mungkin asumsi yang perlu dikonfirmasi.
