---
name: clarity-standardization
description: "Gunakan saat perlu memastikan PRD atau requirement tidak ambigu, istilah konsisten, dan format output mengikuti standar yang bisa dibaca sama oleh semua tim. Trigger: ambigu, tidak jelas, format PRD, standar penulisan, istilah tidak konsisten, requirement tidak terukur."
argument-hint: "Berikan draft PRD atau requirement yang perlu dicek. Skill ini akan melakukan ambiguity check dan standardisasi format."
user-invocable: true
---
# Clarity & Standardization

Pastikan output bisa dibaca dengan interpretasi yang **sama** oleh semua tim — produk, desain, engineering, QA.

## Kapan Digunakan
- Draft PRD sudah ada tapi terasa ambigu atau tidak konsisten
- Tim downstream (architect, QA) memiliki interpretasi berbeda atas requirement yang sama
- Perlu finalisasi dokumen sebelum handoff

## Prosedur

### Ambiguity Check
1. Baca setiap requirement — tandai kalimat yang bisa diinterpretasikan lebih dari satu cara.
2. Cek setiap requirement: apakah bisa diuji/diverifikasi? Jika tidak, perbaiki.
3. Pastikan setiap asumsi sudah ditandai `[ASUMSI]`.

### Standardisasi Istilah
4. Buat glosarium singkat untuk istilah domain yang muncul lebih dari sekali.
5. Pastikan satu konsep = satu nama sepanjang dokumen (tidak berganti-ganti sinonim).

### Standar Kalimat Requirement
6. Setiap requirement mengikuti pola:
   > *"Sistem harus [melakukan X] ketika [kondisi Y] sehingga [outcome Z]."*
7. Kalimat yang tidak mengikuti pola ini → rewrite.

### Final Checklist
- [ ] Problem Statement tidak menyebut solusi atau fitur
- [ ] Setiap persona punya Goal + Pain + Behavior
- [ ] Setiap fitur terhubung ke outcome bisnis
- [ ] Success metrics punya baseline, target, dan cara ukur
- [ ] Semua constraint eksplisit (tidak ada asumsi diam-diam)
- [ ] Feature decomposition tidak menyebut detail teknis
- [ ] Minimal 2 risk item per fitur utama
- [ ] Semua asumsi ditandai `[ASUMSI]`
- [ ] Out-of-scope tercantum eksplisit

## Guardrail

> ⚠️ "User bisa login" dan "sistem harus scalable" bukan requirement — tidak spesifik dan tidak terukur.
> ⚠️ Jika requirement butuh diskusi untuk diinterpretasikan, itu sinyal harus ditulis ulang.

## Output

Kembalikan dokumen yang sudah dikoreksi dengan anotasi inline:
- `~~teks lama~~` → `teks baru` untuk perubahan kalimat
- `[GLOSARIUM] Istilah: definisi` untuk istilah baru yang ditambahkan
- `[AMBIGU → DIPERBAIKI]` sebagai penanda perubahan signifikan
