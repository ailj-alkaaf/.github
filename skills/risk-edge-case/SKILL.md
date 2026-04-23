---
name: risk-edge-case
description: "Gunakan saat perlu mengidentifikasi skenario gagal, penyalahgunaan, ambiguitas, atau edge case dari level konsep produk — sebelum masuk ke desain teknis. Trigger: risk, edge case, misuse, failure scenario, what if, skenario gagal, data tidak valid."
argument-hint: "Deskripsikan fitur atau user flow. Skill ini akan mengidentifikasi risk dan edge case dari perspektif produk."
user-invocable: true
---
# Risk & Edge Case Thinking (Non-technical)

Temukan skenario gagal, penyalahgunaan, dan ambiguitas dari level konsep — sebelum masalah ini muncul di kode.

## Kapan Digunakan
- Fitur atau flow sudah terdefinisi dan perlu di-stress test secara konseptual
- QA butuh dasar untuk test case dari awal
- Perlu memastikan tidak ada kondisi yang behavior-nya tidak terdefinisi

## Prosedur

1. Untuk setiap fitur/user action, tanyakan 4 pertanyaan:
   - **Misuse**: *"Bagaimana jika user menyalahgunakan atau mengeksploitasi fitur ini?"*
   - **Edge input**: *"Bagaimana jika data tidak lengkap, salah format, atau ekstrem (kosong/max/duplikat)?"*
   - **Failure scenario**: *"Bagaimana jika langkah di tengah flow gagal atau terputus?"*
   - **Ambiguity**: *"Apakah ada kondisi di mana behavior yang diharapkan tidak jelas?"*
2. Catat setiap temuan: `[Fitur] — [Kondisi] → [Dampak yang mungkin]`
3. Klasifikasikan:
   - **Butuh keputusan produk sekarang** → masuk AQ (Assumptions & Open Questions)
   - **Bisa ditangani di level teknis** → catatan untuk System Architect
   - **Bisa ditangani di level QA** → catatan untuk test plan

## Guardrail

> ⚠️ Risk di sini adalah risk dari perspektif **produk/bisnis**. Race condition, deadlock, dll → ranah System Architect.
> ⚠️ Jangan hanya list happy path. Minimal 2 risk item per fitur utama.

## Output

```
### Risk & Edge Cases: [Nama Fitur]

| # | Kondisi | Dampak | Tindakan |
|---|---------|--------|----------|
| R-01 | [Misuse/Edge/Failure/Ambiguity] — [kondisi] | [dampak bisnis] | Keputusan Produk / Catatan SA / Catatan QA |
```
